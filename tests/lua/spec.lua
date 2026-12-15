-- Run from the repository root with Lua 5.4. No store or network involved.
package.path = "lua/?.lua;examples/?.lua;" .. package.path
local rc = require("revenuecat")
local count = 0
local function check(ok, name)
    count = count + 1
    assert(ok, name or "assertion " .. count)
end

local function same(a, b, name)
    check(a == b, (name or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a))
end

-- Compile every documented Lua snippet. Keep snippets from a single page in
-- one chunk so earlier imports and declarations are visible to later examples.
for _, page in ipairs({"README.md", "examples/README.md", "docs/API.md"}) do
    local file = assert(io.open(page, "r"))
    local markdown = file:read("a"):gsub("\r\n", "\n")
    file:close()
    local snippets = {}
    for snippet in markdown:gmatch("```lua\n(.-)\n```") do snippets[#snippets + 1] = snippet end
    check(#snippets > 0, page)
    local chunk, failure = load(table.concat(snippets, "\n"), "@" .. page, "t", {})
    check(chunk, failure)
end

check(not rc.isAvailable())
check(not rc.isConfigured())
same(rc.on("customerInfoUpdated", function() end), nil)
local unavailable
rc.getCustomerInfo(function(_, _, code) unavailable = code end)
same(unavailable, "unavailable")

local platform, configured, listener, call, sequence = "ios", false, nil, nil, 0
Json = {null = {}}
Native = {
    has = function(name, method) return name == "JasperRevenueCat" and method == "dispatch" end,
    call = function(name, method)
        if method == "platform" then return platform end
        if method == "isConfigured" then return configured end
        error(method)
    end,
    callAsync = function(name, method, data, callback, options)
        assert(name == "JasperRevenueCat" and method == "dispatch")
        assert(options.thread == "main")
        sequence = sequence + 1
        call = {id = sequence, action = data[1], params = data[2], complete = callback, options = options}
        return call
    end,
    on = function(name, event, handler, owner)
        assert(name == "JasperRevenueCat")
        listener = {event = event, handler = handler, owner = owner}
        return 81
    end,
    off = function(id)
        same(id, 81)
        listener = nil
    end
}

local function valid(name, params)
    same(rc[name](params).action, name, name)
    same(call.params._bridgeVersion, rc.version)
end
local function invalid(name, params)
    local result = rc[name](params)
    same(result.action, "_invalid", name)
    check(type(result.params.reason) == "string")
    check(result.params.apiKey == nil and result.params.productIdentifier == nil)
end

check(rc.isAvailable())
check(rc.supports("configure") and rc.supports("getPromotionalOffer"))
check(rc.supports("getSDKHealthReport") and rc.supports("checkSDKHealth"))
valid("getSDKHealthReport")
valid("checkSDKHealth")
check(not rc.supports("purchaseSubscriptionOption"))
platform = "android"
check(not rc.supports("getSDKHealthReport") and not rc.supports("checkSDKHealth"))
check(rc.supports("purchaseSubscriptionOption") and not rc.supports("getPromotionalOffer"))
check(not rc.supports("typo"))
same(rc.request(22).action, "_invalid")
invalid("configure", {apiKey = "sk_rejected"})
invalid("configure", {apiKey = "other_key"})
invalid("configure", {apiKey = "test_offline", store = "PLAY"})
invalid("configure", {apiKey = "test_offline", diagnosticsEnabled = 0})
invalid("configure", {apiKey = "test_offline", verificationMode = "NO"})
invalid("configure", {apiKey = "test_offline", appUserId = "typo"})
invalid("configure", {apiKey = "test_offline", appUserID = ""})
for _, id in ipairs({"guest", "anonymous", "0", "nil", "id/child", "id\0tail", "[object Object]", string.rep("a", 101)}) do
    invalid("configure", {apiKey = "test_offline", appUserID = id})
    invalid("logIn", {appUserID = id})
end
valid("logIn", {appUserID = string.rep("ñ", 100)})
local savedUTF8 = utf8
utf8 = nil
valid("logIn", {appUserID = string.rep("ñ", 100)})
invalid("logIn", {appUserID = string.rep("ñ", 101)})
utf8 = savedUTF8
invalid("configure", {apiKey = "test_offline", networkTimeout = 0})
invalid("configure", {apiKey = "test_offline", storeKit1Timeout = math.huge})
invalid("configure", {apiKey = "test_offline", introEligibilityWarmupPriority = "MAX"})
valid("configure", {apiKey = "test_offline", introEligibilityWarmupPriority = "UTILITY",
                    networkTimeout = 25.5, storeKit1Timeout = 15})
invalid("configure", false)
local source = {apiKey = "test_offline", preferredLocale = "es-ES", verificationMode = "INFORMATIONAL"}
local owner = {}
local opts = {owner = owner, timeout = 8, thread = "background"}
local state
local returned = rc.configure(source, function(result) state = result end, opts)
same(call.action, "configure")
same(returned, call)
same(call.options.owner, owner)
same(call.options.timeout, 8)
same(opts.thread, "background")
same(source._bridgeVersion, nil)
call.complete({appUserID = "anonymous", a = {b = Json.null}, c = Json.null, verified = false})
same(state.appUserID, "anonymous")
same(state.a.b, nil)
same(state.c, nil)
same(state.verified, false)
local errorCode
rc.getCustomerInfo(function(result, message, code)
    same(result, nil)
    same(message, "Test failure")
    errorCode = code
end, opts)
same(call.options.owner, owner)
call.complete(nil, "Test failure", "rc_42")
same(errorCode, "rc_42")
local emitted
local token = rc.on("customerInfoUpdated", function(info) emitted = info end, owner)
same(listener.owner, owner)
listener.handler({missing = Json.null, a = {b = Json.null}})
same(emitted.a.b, nil)
same(emitted.missing, nil)
rc.off(token)
rc.off(nil)
same(listener, nil)
local info = {entitlements = {active = {pass = {isActive = true}}}, requestDateMillis = 1767225600000}
check(rc.hasEntitlement(info, "pass"))
check(not rc.hasEntitlement(info, "other"))
check(not rc.hasEntitlement(nil, "pass"))
check(not rc.hasEntitlement({entitlements = {active = {pass = {isActive = false}}}}, "pass"))
local context = {offeringIdentifier = "shop", placementIdentifier = "coins",
    targetingContext = {revision = 42, ruleId = "welcome"}}
local product = {identifier = "sku", productCategory = "NON_SUBSCRIPTION", title = "Gold", priceString = "€0.99"}
local pkg = {identifier = "pack", product = product, presentedOfferingContext = context}
local offering = {identifier = "shop", availablePackages = {pkg}}
local params = rc.packageParams(pkg)
valid("purchasePackage", params)
same(call.params.expectedProductIdentifier, "sku")
invalid("purchasePackage", {offeringIdentifier = "shop", packageIdentifier = "pack", expectedProductIdentifier = 1})
invalid("purchaseProduct", {type = "SUBS", productIdentifier = "pass", expectedProductIdentifier = "sku"})
valid("purchasePackage", params)
same(call.params.presentedOfferingContext.placementIdentifier, "coins")
same(call.params.presentedOfferingContext.targetingContext.ruleId, "welcome")
same(call.params.offeringIdentifier, "shop")
same(params.offeringIdentifier, nil)
valid("purchasePackage", {offeringIdentifier = "shop", packageIdentifier = "pack",
    placementIdentifier = "coins", targetingContext = context.targetingContext})
same(call.params.presentedOfferingContext.targetingContext.revision, 42)
valid("purchaseProduct", rc.productParams(product))
same(call.params.type, "INAPP")
valid("purchaseSubscriptionOption", rc.subscriptionOptionParams({productId = "pass", id = "base:offer",
    presentedOfferingContext = context}))
same(call.params.productIdentifier, "pass")
same(call.params.optionIdentifier, "base:offer")
valid("presentPaywall", rc.paywallParams(offering))
valid("presentPaywallIfNeeded", rc.paywallParams(offering, "premium"))
same(call.params.requiredEntitlementIdentifier, "premium")
invalid("presentPaywall", rc.paywallParams(offering, "premium"))
valid("presentPaywall", rc.paywallParams(offering))
same(call.params.presentedOfferingContext, context)
valid("trackCustomPaywallImpression", rc.paywallParams(offering))
same(call.params.offeringId, "shop")
valid("purchasePackage", {offeringIdentifier = "shop", packageIdentifier = "pack", signedDiscountTimestamp = 1690000000000})
same(call.params.signedDiscountTimestamp, "1690000000000")
valid("purchasePackage", {offeringIdentifier = "shop", packageIdentifier = "pack", signedDiscountHandle = "native-id"})
valid("purchaseProduct", {type = "SUBS", productIdentifier = "premium", storeReplacementMode = "DEFERRED",
    googleOldProductId = "old", addOnPackages = {params}})
same(call.params.addOnPackages[1].expectedProductIdentifier, "sku")
same(call.params.addOnPackages[1].presentedOfferingContext.placementIdentifier, "coins")
invalid("purchaseProduct", {type = "INAPP", productIdentifier = "gold", addOnPackages = {params}})
invalid("purchaseProduct", {type = "SUBS", productIdentifier = "pass",
    addOnStoreProducts = {{type = "INAPP", productIdentifier = "gold"}}})
local extras = {}
for i = 1, 49 do extras[i] = {productIdentifier = "pass" .. i, optionIdentifier = "monthly"} end
valid("purchaseSubscriptionOption", {productIdentifier = "pass", optionIdentifier = "monthly",
    addOnSubscriptionOptions = extras})
invalid("purchaseSubscriptionOption", {productIdentifier = "pass", optionIdentifier = "monthly",
    addOnSubscriptionOptions = extras, addOnPackages = {params}})
for _, item in ipairs({
    {}, {productIdentifier = "wrong"}, {packageIdentifier = "pack"},
    {packageIdentifier = "pack", presentedOfferingContext = context, offeringIdentifier = "conflict"},
    {packageIdentifier = "pack", presentedOfferingContext = context, placementIdentifier = "conflict"},
    {packageIdentifier = "pack", presentedOfferingContext = context, targetingContext = {revision = 1, ruleId = "x"}},
    {packageIdentifier = "pack", offeringIdentifier = "ok", signedDiscountTimestamp = "1", signedDiscountHandle = "h"},
    {packageIdentifier = "pack", offeringIdentifier = "ok", signedDiscountTimestamp = "1", winBackOfferID = "2"},
    {packageIdentifier = "pack", offeringIdentifier = "ok", quantity = 11},
    {packageIdentifier = "pack", offeringIdentifier = "ok", quantity = 1.5},
    {packageIdentifier = "pack", offeringIdentifier = "ok", signedDiscountTimestmp = 123},
    {packageIdentifier = "pack", offeringIdentifier = "ok", addOnPackages = {{packageIdentifier = "bad"}}},
    {packageIdentifier = "pack", offeringIdentifier = "ok", addOnStoreProducts = {{productIdentifier = "bad"}}},
    {packageIdentifier = "pack", offeringIdentifier = "ok", googleReplacementMode = 0},
    {packageIdentifier = "pack", offeringIdentifier = "ok", storeReplacementMode = "DEFERRED"},
    {packageIdentifier = "pack", offeringIdentifier = "ok", storeReplacementMode = "INVALID", googleOldProductId = "x"},
    {packageIdentifier = "pack", offeringIdentifier = "ok", targetingContext = {revision = -1, ruleId = "x"}}
}) do invalid("purchasePackage", item) end
invalid("purchaseProduct", {productIdentifier = "A", type = "WRONG"})
invalid("purchaseProduct", {productIdentifier = "A", type = "INAPP", googleBasePlanId = "bad"})
invalid("purchaseSubscriptionOption", {productIdentifier = "x"})
invalid("getProducts", {type = "SUBS", productIdentifiers = {}})
invalid("getProducts", {type = "SUBS", productIdentifiers = {[1] = "one", [3] = "three"}})
valid("getProducts", {type = "SUBS", productIdentifiers = {"pass", "pass2"}})
invalid("canMakePayments", {features = {5}})
invalid("getCustomerInfo", {fetchPolicy = "STALE"})
valid("getCustomerInfo", {fetchPolicy = "FETCH_CURRENT"})
valid("purchaseProduct", {type = "SUBS", productIdentifier = "p", seats = 2,
    suppressStoreMultiSeatInvitationSheet = true})
invalid("purchaseProduct", {type = "INAPP", productIdentifier = "p", seats = 1})
invalid("purchaseProduct", {type = "SUBS", productIdentifier = "p", seats = 1, quantity = 1})
invalid("purchaseProduct", {type = "SUBS", productIdentifier = "p", seats = 0})
valid("showPaywallView", {frame = {x = 0.1, y = 0, width = 0.9, height = 1}, customVariables = {a = false, b = 2}})
invalid("showPaywallView", {frame = {x = 0.2, y = 0, width = 1, height = 1}})
invalid("showPaywallView", {frame = {x = 0/0, y = 0, width = 1, height = 1}})
invalid("showPaywallView", {footer = true, customVariables = {a = "bad"}})
invalid("presentPaywall", {customPurchaseLogic = true})
invalid("presentPaywall", {interceptPurchaseInitiation = true})
invalid("showPaywallView", {requirePurchaseApproval = true})
invalid("showPaywallView", {interceptPurchaseInitiaton = true})
invalid("showPaywallView", {offeringId = "wrong"})
invalid("showPaywallView", {condensed = true})
valid("showPaywallView", {footer = true, condensed = true})
invalid("presentPaywall", {footer = true})
invalid("presentPaywall", {requiredEntitlementIdentifier = "pro"})
invalid("presentPaywallIfNeeded", {})
valid("presentPaywallIfNeeded", {requiredEntitlementIdentifier = "pro", displayCloseButton = false})
invalid("presentPaywall", {presentationMode = "broken"})
invalid("showPaywallView", {interceptPurchaseInitiation = true, customPurchaseLogic = true})
invalid("showPaywallView", {interceptPurchaseInitiation = true, approvalTimeout = 0})
valid("showPaywallView", {interceptPurchaseInitiation = true, approvalTimeout = 1})
invalid("resolvePaywallApproval", {requestId = "r"})
valid("resolvePaywallApproval", {requestId = "r", proceed = false})
invalid("presentPaywall", {customVariables = {nested = {}}})
valid("presentPaywall", {customVariables = {}})
same(call.params.customVariables, nil)
invalid("completeCheckpointPaywall", {result = "bad"})
invalid("completeCheckpointPaywall", {result = "CLOSED"})
valid("completeCheckpointPaywall", {requestId = "r", result = "NAVIGATED_BACK"})
invalid("presentCheckpoint", {identifier = "1invalid"})
invalid("presentCheckpoint", {identifier = "not valid"})
invalid("presentCheckpoint", {identifier = string.rep("a", 256)})
valid("presentCheckpoint", {identifier = "test_one-2"})
same(call.options.timeout, 300)
rc.presentCheckpoint({identifier = "test"}, nil, {timeout = 51})
same(call.options.timeout, 51)
invalid("detachCheckpoint", {callId = ""})
valid("detachCheckpoint", {callId = "call", activePaywallRequestId = "pending"})
invalid("resolveCheckpointError", {outcome = {type = "show"}})
valid("resolveCheckpointError", {requestId = "1", outcome = {type = "show", dialog = {buttonTitle = "OK", message = "Offline"}}})
valid("setAttributes", {attributes = {locale = "de", previous = Json.null}})
same(call.params.attributes.previous, Json.null)
invalid("setAttributes", {attributes = {locale = 4}})
invalid("spendVirtualCurrencies", {amounts = {GOLD = 0}})
invalid("spendVirtualCurrencies", {amounts = {GOLD = 0.5}})
valid("spendVirtualCurrencies", {amounts = {GOLD = 10}})
invalid("trackAdRevenue", {data = {}})
valid("trackAdRevenue", {data = {mediatorName = "custom", adUnitId = "unit", adFormat = "banner",
    impressionId = "view", revenueMicros = 11000, currency = "EUR", precision = "exact"}})
check(not rc.transactionKey({transaction = {productIdentifier = "sku", transactionIdentifier = "id"}}))
check(not rc.transactionKey({transaction = {deduplicationKey = " "}}))
check(not rc.transactionKey(info))

local wallet = require("wallet")
local saves, writeError, recovery, loadError, output = {}, nil, nil, nil, {}
local function clone(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = clone(v) end
    return out
end
SaveGame = {
    read = function(slot)
        if loadError or not saves[slot] then return nil, {code = loadError or "not_found"} end
        return clone(saves[slot]), {recoveredFrom = recovery}
    end,
    write = function(slot, data, options)
        if writeError == "quota" then return false, {code = "quota"} end
        saves[slot] = clone(data)
        options.onComplete(not writeError, {code = writeError})
        return true
    end
}
local function done(...) output = {...} end
local catalog = {sku = 99, more = 200}
local transaction = {customerInfo = info, transaction = {productIdentifier = "sku", deduplicationKey = "ios:transaction:13"}}
wallet.credit("test", catalog, transaction, done)
same(output[1], 99)
same(output[3], true)
wallet.credit("test", catalog, transaction, done)
same(output[1], 99)
same(output[3], false)
transaction.transaction.productIdentifier = "more"
wallet.credit("test", catalog, transaction, done)
same(output[2], "transaction_conflict")
transaction.transaction.productIdentifier = "sku"
transaction.transaction.quantity = 2
transaction.transaction.deduplicationKey = "android:token:other"
writeError = "io"
wallet.credit("test", catalog, transaction, done)
same(output[2], "io")
writeError = nil
wallet.credit("test", catalog, transaction, done)
same(output[1], 297)
same(output[3], false)
wallet.credit("test", catalog, {}, done)
same(output[2], "missing_transaction")
wallet.credit("test", {}, transaction, done)
same(output[2], "unknown_product")
loadError = "corrupt"
wallet.credit("test", catalog, transaction, done)
same(output[2], "read_failed")
loadError, recovery = nil, 1
wallet.credit("test", catalog, transaction, done)
same(output[2], "reconciliation_required")
recovery, writeError = nil, "quota"
wallet.credit("other", catalog, transaction, done)
same(output[2], "quota")
writeError = nil
wallet.daily("benefit", "pass", 100, info, done)
same(output[1], 100)
same(output[3], true)
wallet.daily("benefit", "pass", 100, info, done)
same(output[1], 100)
same(output[3], false)
info.requestDateMillis = info.requestDateMillis - 86400000
wallet.daily("benefit", "pass", 100, info, done)
same(output[1], 100)
same(output[3], false)
info.requestDateMillis = info.requestDateMillis + 172800000
wallet.daily("benefit", "pass", 100, info, done)
same(output[1], 200)
same(output[3], true)
wallet.daily("benefit", "other", 100, info, done)
same(output[2], "inactive")

local Store = require("store")
local active
local unconfigured = Store.new({entitlement = "pass"}, function() end)
unconfigured:start(done)
same(output[2], "missing_public_key")
same(listener, nil)
local store = Store.new({publicKeys = {android = "test_offline"}, entitlement = "pass", appUserID = "player"},
    function(enabled) active = enabled end)
store:start(done)
same(call.action, "configure")
same(call.params.appUserID, "player")
configured = true
call.complete({appUserID = "player", isAnonymous = false})
same(call.action, "getCustomerInfo")
same(call.params.fetchPolicy, "FETCH_CURRENT")
call.complete(info)
check(active)
listener.handler({entitlements = {active = {}}})
check(not active)
store:shop("hidden", done)
call.complete(Json.null)
same(output[2], "hidden")
store:shop("coins", done)
same(call.params.placementIdentifier, "coins")
call.complete(offering)
local row = output[1][1]
same(row.price, "€0.99")
local otherStore = Store.new({entitlement = "pass"}, function() end)
otherStore.ready = true
otherStore:buy(row, done)
same(output[2], "reload_shop")
store:buy(nil, done)
same(output[2], "reload_shop")
store:buy(row, done)
same(call.action, "purchasePackage")
same(call.params.presentedOfferingContext, context)
store:buy(row, done)
same(output[2], "busy")
store:restore(done)
same(output[2], "busy")
call.complete(transaction)
same(output[1], transaction)
same(output[3], "player")
check(active)
store:restore(done)
same(call.action, "restorePurchases")
store:buy(row, done)
same(output[2], "busy")
store:switch("second", done)
same(output[2], "busy")
store:restore(done)
same(output[2], "busy")
call.complete(info)
same(output[1], info)
store:shop("shop", done)
local old = call
store:switch("second", done)
check(not active)
same(call.action, "logIn")
old.complete(offering)
same(output[2], "identity_changed")
call.complete({customerInfo = info, created = false})
check(active)
store:buy(row, done)
same(output[2], "reload_shop")
store:switch(nil, done)
same(call.action, "logOut")
call.complete({entitlements = {active = {}}})
same(call.action, "getAppUserID")
call.complete("anonymous-user")
same(store.accountID, "anonymous-user")
check(not active)
store:close()
same(listener, nil)
store:start(done)
same(call.action, "getState")
call.complete({appUserID = "anonymous", isAnonymous = true})
same(call.action, "getCustomerInfo")
call.complete(info)
check(active)
store:close()
configured = false
store:start(done)
same(call.action, "configure")
configured = true
call.complete(nil, "Initialized on another screen", "already_configured")
same(call.action, "getState")
call.complete({appUserID = "previous", isAnonymous = false})
same(output[2], "user_mismatch")
same(listener, nil)
store:start(done)
store:close()
call.complete({appUserID = "anonymous", isAnonymous = true})
same(output[2], "identity_changed")
check(not store.ready)

local flows = require("flows")
flows.paywall("coins", "pass", {title = "Offer"}, done)
call.complete(offering)
same(call.action, "presentPaywallIfNeeded")
same(call.params.requiredEntitlementIdentifier, "pass")
same(call.params.presentedOfferingContext.placementIdentifier, "coins")
call.complete({result = "PURCHASED"})
same(output[1].result, "PURCHASED")
flows.paywall("none", "pro", nil, done)
call.complete(nil)
same(output[2], "hidden")

local events = {}
Native.on = function(_, event, handler)
    events[event] = handler
    return event
end
Native.off = function(event) events[event] = nil end
local grants = {}
store.config.onPurchase = function(result, account)
    grants[#grants + 1] = {account = account, key = rc.transactionKey(result)}
end
store:start(done)
call.complete({appUserID = "guest-1", isAnonymous = true})
call.complete(info)
same(store.accountID, "guest-1")
store:shop("coins", done)
call.complete(offering)
row = output[1][1]
local answer, before = nil, sequence
store.config.authorize = function() error("Test confirmation UI unavailable") end
store:buy(row, done)
same(output[2], "approval_denied")
same(store.paying, false)
same(sequence, before)
store.config.authorize = function(package, account, decide)
    same(package.identifier, pkg.identifier)
    same(account, "guest-1")
    answer = decide
end
store:buy(row, done)
same(sequence, before)
store:switch("someone", done)
same(output[2], "busy")
answer("true")
same(output[2], "approval_denied")
answer(true)
same(sequence, before)
store:buy(row, done)
local late = answer
store:cancelApproval()
same(output[2], "approval_denied")
store:buy(row, done)
late(true)
same(sequence, before)
answer(true)
answer(true)
same(sequence, before + 1)
same(call.action, "purchasePackage")
store.config.authorize = nil
local purchaseEvent = events.purchaseCompleted
local purchasePayload = {callId = call.id + 1, transaction = transaction.transaction}
purchaseEvent(purchasePayload)
same(#grants, 0)
purchasePayload.callId = call.id
purchaseEvent(purchasePayload)
same(#grants, 1)
same(grants[1].account, "guest-1")
same(grants[1].key, rc.transactionKey(transaction))
same(events.purchaseCompleted, nil)
call.complete(transaction)
same(#grants, 1)
same(output[3], "guest-1")
store:buy(row, done)
call.complete(nil, "cancel", "user_cancelled")
same(output[2], "user_cancelled")
same(#grants, 1)
same(events.purchaseCompleted, nil)
store:buy(row, done)
purchaseEvent = events.purchaseCompleted
purchasePayload.callId = call.id
store:close()
store:start(done)
same(output[2], "busy")
call.complete(transaction)
same(#grants, 2)
same(grants[2].account, "guest-1")
purchaseEvent(purchasePayload)
same(#grants, 2)
check(not next(events))
store:start(done)
call.complete({appUserID = "guest-2", isAnonymous = true})
call.complete(info)
store:buy(row, done)
same(output[2], "reload_shop")
store:shop("coins", done)
call.complete(offering)
store.config.authorize = function(_, _, decide) answer = decide end
before = sequence
store:buy(output[1][1], done)
store:close()
answer(true)
same(output[2], "approval_denied")
same(sequence, before)
check(not next(events))
local close = flows.embedded(offering, function(package, answer)
    same(package.identifier, pkg.identifier)
    answer(false)
end, done)
same(call.action, "showPaywallView")
same(call.params.interceptPurchaseInitiation, true)
call.complete({kind = "paywall"})
events.paywallPurchaseInitiated({requestId = "request", packageBeingPurchased = pkg})
same(call.action, "resolvePaywallApproval")
same(call.params.proceed, false)
close()
same(call.action, "dismissView")
check(not next(events))

local resolveLater, attempts = nil, 0
local stopCustom = flows.custom(offering, function(package, answer)
    same(package.identifier, pkg.identifier)
    attempts = attempts + 1
    answer("CANCELLATION")
    answer("SUCCESS")
end, function(resolve) resolveLater = resolve end, done)
same(call.action, "showPaywallView")
same(call.params.customPurchaseLogic, true)
call.complete({kind = "paywall"})
local paymentRequest = {requestId = "custom", packageBeingPurchased = pkg}
events.paywallPurchaseRequested(paymentRequest)
events.paywallPurchaseRequested(paymentRequest)
same(attempts, 1)
same(call.params.requestId, "custom")
same(call.params.result, "CANCELLATION")
events.paywallRestoreRequested({requestId = "restore"})
resolveLater("SUCCESS")
same(call.action, "resolvePaywallRequest")
same(call.params.requestId, "restore")
same(call.params.result, "SUCCESS")
events.paywallRestoreRequested({requestId = "late"})
stopCustom()
resolveLater("SUCCESS")
same(call.action, "dismissView")
check(not next(events))
flows.custom(offering, function() error("fixture") end, nil, done)
call.complete(nil, "wrong mode", "purchase_mode_mismatch")
same(output[2], "purchase_mode_mismatch")
check(not next(events))

flows.androidSubscription({productId = "pass", id = "base:intro"}, "old", "CHARGE_FULL_PRICE", true, done)
same(call.action, "purchaseSubscriptionOption")
same(call.params.googleOldProductId, "old")
same(call.params.googleIsPersonalizedPrice, true)
platform = "ios"
flows.applePromotion(pkg, {identifier = "signed"}, done)
same(call.action, "getPromotionalOffer")
call.complete(nil, "Invalid discount", "offer_unavailable")
same(output[2], "offer_unavailable")
same(call.action, "getPromotionalOffer")
flows.applePromotion(pkg, {identifier = "signed"}, done)
call.complete({signedDiscountHandle = "handle"})
same(call.action, "purchasePackage")
same(call.params.signedDiscountHandle, "handle")
flows.appleWinBack(pkg, {identifier = "back"}, done)
same(call.params.winBackOfferID, "back")
same(call.action, "purchasePackage")
flows.redeem("https://offline.invalid", done)
same(call.action, "isWebPurchaseRedemptionURL")
call.complete(false)
same(output[2], "unrecognized_link")
flows.redeem("https://offline.invalid", done)
call.complete(true)
same(call.action, "redeemWebPurchase")
call.complete({result = "EXPIRED"})
same(output[2], "EXPIRED")

local detach = flows.checkpoint("start", "cp-1", done)
same(call.action, "presentCheckpoint")
local pending = call
events.checkpointPaywallRequested({callId = "cp-1", requestId = "render", params = {offering = offering}})
same(call.action, "presentPaywall")
call.complete({result = "RESTORED"})
same(call.action, "completeCheckpointPaywall")
same(call.params.result, "CONTINUED")
pending.complete({customer = info})
check(not next(events))
detach()
local stop = flows.checkpoint("start", "cp-2", done)
stop()
same(call.action, "detachCheckpoint")
check(not next(events))
print("PASS " .. count .. " Lua assertions")
