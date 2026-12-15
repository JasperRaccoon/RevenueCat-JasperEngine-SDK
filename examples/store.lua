-- App-lifetime controller. Inject platform keys and identifiers at startup.
-- Copy this file alongside revenuecat.lua. Use a single instance per game.
local rc = require("revenuecat")
local Store = {}
Store.__index = Store

function Store.new(config, onAccess)
    return setmetatable({config = config, onAccess = onAccess, generation = 0, controller = {}}, Store)
end

function Store:apply(info)
    self.onAccess(rc.hasEntitlement(info, self.config.entitlement), info)
end

function Store:start(done)
    if not rc.isAvailable() then return done(nil, "unavailable") end
    if self.listener then return done(nil, "already_started") end
    if self.paying or self.changing or self.restoring then return done(nil, "busy") end
    local generation = self.generation
    self.listener = rc.on("customerInfoUpdated", function(info)
        if self.ready then self:apply(info) end
    end)
    local function configured(state, message, code)
        if self.generation ~= generation then return done(nil, "identity_changed") end
        if code == "already_configured" then return rc.getState(configured) end
        if code then self:close() return done(nil, code) end
        local id = self.config.appUserID
        if id and id ~= state.appUserID then return self:switch(id, done) end
        -- An existing identified user must log out explicitly before guest play.
        if not id and not state.isAnonymous then self:close() return done(nil, "user_mismatch") end
        if not state.appUserID then self:close() return done(nil, "missing_account") end
        self.accountID = state.appUserID
        self.ready = true
        self:refresh(done)
    end
    if rc.isConfigured() then
        rc.getState(configured)
    else
        local keys = self.config.publicKeys
        local key = type(keys) == "table" and keys[rc.platform()]
        if type(key) ~= "string" or key == "" then
            self:close()
            return done(nil, "missing_public_key")
        end
        rc.configure({
            apiKey = key,
            appUserID = self.config.appUserID,
            adTrackingEnabled = false,
            deviceIdentifierCollectionMode = "MANUAL_ONLY"
        }, configured)
    end
end

function Store:refresh(done)
    if not self.ready then return done(nil, "not_ready") end
    local generation = self.generation
    rc.getCustomerInfo({fetchPolicy = "FETCH_CURRENT"}, function(info, message, code)
        if generation ~= self.generation then return done(nil, "identity_changed") end
        if info then self:apply(info) end
        done(info, code)
    end)
end

-- Pass nil only after explicit account logout.
function Store:switch(id, done)
    if not self.listener then return done(nil, "not_ready") end
    if self.paying or self.changing or self.restoring then return done(nil, "busy") end
    self.changing, self.ready = true, false
    self.accountID = nil
    self.generation = self.generation + 1
    self.onAccess(false)
    local generation = self.generation
    local function confirmed(account, info, code)
        self.changing = false
        if generation ~= self.generation then return done(nil, "identity_changed") end
        if code then return done(nil, code) end
        if not account then return done(nil, "missing_account") end
        self.config.appUserID = id
        self.accountID = account
        self.ready = true
        self:apply(info)
        done(info)
    end
    local function changed(value, message, code)
        if code or generation ~= self.generation then return confirmed(nil, nil, code) end
        if id then return confirmed(id, value.customerInfo) end
        -- The new guest has its own SDK ID. The original ID in CustomerInfo can be an alias.
        rc.getAppUserID(function(account, _, failure) confirmed(account, value, failure) end)
    end
    if id then rc.logIn({appUserID = id}, changed) else rc.logOut(changed) end
end

-- Show package.product.title and .priceString. A placement may be intentionally hidden.
function Store:shop(placement, done)
    if not self.ready then return done(nil, "not_ready") end
    local generation = self.generation
    rc.getCurrentOfferingForPlacement({placementIdentifier = placement}, function(offering, message, code)
        if generation ~= self.generation then return done(nil, "identity_changed") end
        if not offering then return done(nil, code or "hidden") end
        local rows = {}
        for index, pkg in ipairs(offering.availablePackages) do
            rows[index] = {package = pkg, title = pkg.product.title, price = pkg.product.priceString,
                generation = generation, controller = self.controller}
        end
        done(rows, nil, offering)
    end)
end

local function purchase(self, params, generation, done)
    local account, notify = self.accountID, self.config.onPurchase
    local request, listener
    local function deliver(result)
        rc.off(listener)
        listener = nil
        local handler = notify
        notify = nil
        if handler and result then handler(result, account) end
    end
    if notify then
        listener = rc.on("purchaseCompleted", function(event)
            if request and event.callId == request.id then deliver(event) end
        end)
    end
    -- Keep this call independent of any shop scene's owner or timeout.
    request = rc.purchasePackage(params, function(result, message, code)
        self.paying = false
        deliver(result)
        if result and generation == self.generation then self:apply(result.customerInfo) end
        done(result, code, account)
    end)
end

-- Call on a player tap. The optional config.onPurchase(result, accountID) handles
-- fulfillment. Use wallet.credit there for local consumables. done is for UI.
function Store:buy(row, done)
    if not self.ready or type(row) ~= "table" or row.controller ~= self.controller
        or row.generation ~= self.generation then return done(nil, "reload_shop") end
    if self.paying or self.restoring then return done(nil, "busy") end
    local generation, account = self.generation, self.accountID
    local params = rc.packageParams(row.package)
    self.paying = true
    if self.config.authorize == nil then return purchase(self, params, generation, done) end
    -- For a mandatory decision, own the UI and wait before calling RevenueCat.
    -- Late, repeated and non-boolean answers cannot trigger a payment.
    local function decide(allowed)
        if self.pendingDecision ~= decide then return end
        self.pendingDecision = nil
        if allowed == true and self.ready and generation == self.generation and account == self.accountID then
            return purchase(self, params, generation, done)
        end
        self.paying = false
        done(nil, "approval_denied", account)
    end
    self.pendingDecision = decide
    local ok, failure = pcall(self.config.authorize, row.package, account, decide)
    if not ok then
        if self.pendingDecision == decide then return decide(false) end
        -- A decision was already delivered. Do not retry or report a second outcome.
        error(failure, 0)
    end
end

function Store:cancelApproval()
    if self.pendingDecision then self.pendingDecision(false) end
end

-- Connect to an explicit Restore Purchases button.
function Store:restore(done)
    if not self.ready then return done(nil, "not_ready") end
    if self.paying or self.restoring then return done(nil, "busy") end
    self.restoring = true
    local generation = self.generation
    rc.restorePurchases(function(info, message, code)
        self.restoring = false
        if generation ~= self.generation then return done(nil, "identity_changed") end
        if info then self:apply(info) end
        done(info, code)
    end)
end

function Store:close()
    rc.off(self.listener)
    self.listener, self.ready, self.accountID = nil, false, nil
    self.generation = self.generation + 1
    self:cancelApproval()
end

return Store
