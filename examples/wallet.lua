-- Local example. One dedicated SaveGame slot per game account and environment.
-- Only this module writes that slot. For cross-device balances, use an authoritative
-- account ledger or RevenueCat Virtual Currencies. Never combine both for one SKU.
local rc = require("revenuecat")
local wallet = {}

local function positive(n)
    return type(n) == "number" and n % 1 == 0 and n >= 1 and n <= 2147483647
end

-- Pass a successful direct purchase or paywallPurchaseCompleted event.
-- catalog maps the expected store product identifiers to units per item.
-- done(balance, errorCode, applied) fires after the save lands.
function wallet.credit(slot, catalog, result, done)
    local key = rc.transactionKey(result)
    if not key then return done(nil, "missing_transaction") end
    local tx = result.transaction
    local product = tx.productIdentifier
    local units = catalog[product]
    if not positive(units) then return done(nil, "unknown_product") end
    local count = tx.quantity or 1
    if not positive(count) or count > 10 then return done(nil, "invalid_quantity") end

    local data, info = SaveGame.read(slot)
    if not data then
        if not info or info.code ~= "not_found" then return done(nil, "read_failed") end
        data = {balance = 0, credits = {}}
    elseif info and info.recoveredFrom then
        return done(nil, "reconciliation_required")
    end
    if type(data) ~= "table" or type(data.credits) ~= "table" or type(data.balance) ~= "number"
        or data.balance < 0 or data.balance % 1 ~= 0 then return done(nil, "invalid_wallet") end

    local applied = data.credits[key] == nil
    if applied then
        if data.balance > 9007199254740991 - units * count then return done(nil, "overflow") end
        data.balance = data.balance + units * count
        data.credits[key] = product
    elseif data.credits[key] ~= product then
        return done(nil, "transaction_conflict")
    end

    -- Save even a replay. Jasper's read may include a previous queued or failed
    -- write. Rewriting the complete snapshot lets a retry make it durable.
    local ok, err = SaveGame.write(slot, data, {onComplete = function(saved, problem)
        if saved then done(data.balance, nil, applied)
        else done(nil, problem and problem.code or "write_failed") end
    end})
    if not ok then done(nil, err and err.code or "write_failed") end
end

-- A subscription benefit once per UTC date, using RevenueCat's response time.
-- Use a separate dedicated slot. Call only with a fresh FETCH_CURRENT result.
function wallet.daily(slot, entitlement, units, info, done)
    if not rc.hasEntitlement(info, entitlement) then return done(nil, "inactive") end
    if not positive(units) then return done(nil, "invalid_amount") end
    local now = info.requestDateMillis
    if type(now) ~= "number" or now <= 0 or now % 1 ~= 0 then return done(nil, "missing_time") end
    local day = math.floor(now / 86400000)
    local data, status = SaveGame.read(slot)
    if not data then
        if not status or status.code ~= "not_found" then return done(nil, "read_failed") end
        data = {balance = 0, day = -1}
    elseif status and status.recoveredFrom then
        return done(nil, "reconciliation_required")
    end
    if type(data) ~= "table" or type(data.day) ~= "number" or type(data.balance) ~= "number"
        or data.balance < 0 or data.balance % 1 ~= 0 or data.day % 1 ~= 0 then
        return done(nil, "invalid_wallet")
    end
    local applied = day > data.day
    if applied then
        if data.balance > 9007199254740991 - units then return done(nil, "overflow") end
        data.balance = data.balance + units
        data.day = day
    end
    local ok, err = SaveGame.write(slot, data, {onComplete = function(saved, problem)
        if saved then done(data.balance, nil, applied)
        else done(nil, problem and problem.code or "write_failed") end
    end})
    if not ok then done(nil, err and err.code or "write_failed") end
end

return wallet
