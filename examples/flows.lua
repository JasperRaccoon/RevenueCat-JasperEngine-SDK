-- Optional recipes. Call purchase functions only from a player's confirmed action.
-- done(result, code) is the examples' shorter adapter for the SDK's three arguments.
local rc = require("revenuecat")
local flows = {}

local function finish(done)
    return function(result, _, code) done(result, code) end
end

---@param placement string
---@param entitlement string
---@param variables table<string,string|number|boolean>|nil
function flows.paywall(placement, entitlement, variables, done)
    rc.getCurrentOfferingForPlacement({placementIdentifier = placement}, function(offer, _, code)
        if not offer then return done(nil, code or "hidden") end
        local params = rc.paywallParams(offer, entitlement)
        params.customVariables = variables
        params.displayCloseButton = true
        rc.presentPaywallIfNeeded(params, finish(done))
    end)
end

-- Optional native initiation event. The iOS fallback UI can bypass this hook.
-- Use store.lua with config.authorize for a mandatory decision before purchase.
-- Respond once with a boolean before the timeout. Return value closes the view.
function flows.embedded(offer, authorize, done)
    local gate, dismissed
    local function clear()
        rc.off(gate)
        rc.off(dismissed)
        gate, dismissed = nil, nil
    end
    gate = rc.on("paywallPurchaseInitiated", function(event)
        local answered = false
        authorize(event.packageBeingPurchased, function(allow)
            if not gate or answered then return end
            answered = true
            rc.resolvePaywallApproval({requestId = event.requestId, proceed = allow == true})
        end)
    end)
    dismissed = rc.on("viewDismissed", clear)
    local params = rc.paywallParams(offer)
    params.frame = {x = 0.05, y = 0.1, width = 0.9, height = 0.8}
    params.interceptPurchaseInitiation = true
    params.approvalTimeout = 30
    rc.showPaywallView(params, function(view, _, code)
        if code then clear() end
        done(view, code)
    end)
    return function()
        if dismissed then
            clear()
            rc.dismissView()
        end
    end
end

-- Only for an existing MY_APP integration. The game handles store completion
-- and RevenueCat synchronization. Pass two app-specific functions:
-- purchase(package, resolve) and restore(resolve). Resolve only when finished.
function flows.custom(offer, purchase, restore, done)
    local active, responding = true, {}
    local buyToken, restoreToken, dismissed
    local function clear()
        active = false
        rc.off(buyToken)
        rc.off(restoreToken)
        rc.off(dismissed)
    end
    local function receive(request, operation)
        local id = request.requestId
        if not active or responding[id] then return end
        responding[id] = true
        local answered = false
        local function resolve(result)
            if not active or answered then return end
            answered = true
            local params = {requestId = id, result = result}
            if result ~= "SUCCESS" and result ~= "CANCELLATION" then
                params.result, params.errorMessage = "ERROR", "Operation could not be completed"
            end
            rc.resolvePaywallRequest(params)
        end
        if not pcall(operation, resolve) then resolve("ERROR") end
    end
    buyToken = rc.on("paywallPurchaseRequested", function(request)
        receive(request, function(resolve) purchase(request.packageBeingPurchased, resolve) end)
    end)
    restoreToken = rc.on("paywallRestoreRequested", function(request) receive(request, restore) end)
    dismissed = rc.on("viewDismissed", clear)
    local params = rc.paywallParams(offer)
    params.customPurchaseLogic = true
    rc.showPaywallView(params, function(view, _, code)
        if code then clear() end
        done(view, code)
    end)
    return function()
        if active then
            clear()
            rc.dismissView()
        end
    end
end

-- Use a real option from product.subscriptionOptions. A replacement mode requires
-- a previous subscription product ID. Omit both when making a first purchase.
function flows.androidSubscription(option, oldProduct, mode, personalized, done)
    if not rc.supports("purchaseSubscriptionOption") then return done(nil, "unsupported") end
    local params = rc.subscriptionOptionParams(option)
    params.googleOldProductId = oldProduct
    params.storeReplacementMode = mode
    params.googleIsPersonalizedPrice = personalized
    rc.purchaseSubscriptionOption(params, finish(done))
end

-- Use the discount the player selected, including its local price and period.
-- A failed signature never falls back to a full-price purchase.
function flows.applePromotion(package, discount, done)
    if not rc.supports("getPromotionalOffer") then return done(nil, "unsupported") end
    if not discount or not discount.identifier then return done(nil, "offer_unavailable") end
    local query = {packageIdentifier = package.identifier, presentedOfferingContext = package.presentedOfferingContext,
        expectedProductIdentifier = package.product.identifier, discountIdentifier = discount.identifier}
    rc.getPromotionalOffer(query, function(offer, _, code)
        if not offer or not offer.signedDiscountHandle then return done(nil, code or "offer_unavailable") end
        local params = rc.packageParams(package)
        params.signedDiscountHandle = offer.signedDiscountHandle
        rc.purchasePackage(params, finish(done))
    end)
end

function flows.appleWinBack(package, selectedOffer, done)
    if not rc.supports("getEligibleWinBackOffers") then return done(nil, "unsupported") end
    if not selectedOffer or not selectedOffer.identifier then return done(nil, "offer_unavailable") end
    local params = rc.packageParams(package)
    params.winBackOfferID = selectedOffer.identifier
    rc.purchasePackage(params, finish(done))
end

-- Only accept deep links delivered to the verified app route. Do not log them.
function flows.redeem(link, done)
    rc.isWebPurchaseRedemptionURL({url = link}, function(recognized, _, code)
        if not recognized then return done(nil, code or "unrecognized_link") end
        rc.redeemWebPurchase({url = link}, function(response, _, failure)
            if failure then return done(nil, failure) end
            if response.result ~= "SUCCESS" then return done(nil, response.result) end
            done(response.customerInfo)
        end)
    end)
end

-- An experimental checkpoint with an app-owned paywall presenter. A game's
-- own screen can replace presentPaywall. Complete every presentation once.
function flows.checkpoint(identifier, callId, done)
    local listener = rc.on("checkpointPaywallRequested", function(request)
        if request.callId ~= callId then return end
        local options = rc.paywallParams(request.params.offering)
        options.customVariables = request.params.customVariables
        rc.presentPaywall(options, function(response)
            local outcome = "NAVIGATED_BACK"
            if response then
                if response.result == "CANCELLED" then outcome = "CLOSED"
                elseif response.result == "PURCHASED" or response.result == "RESTORED" then
                    outcome = "CONTINUED"
                end
            end
            rc.completeCheckpointPaywall({requestId = request.requestId, result = outcome})
        end)
    end)
    rc.presentCheckpoint({identifier = identifier, callId = callId, useCustomPaywallPresenter = true},
        function(result, _, code)
            rc.off(listener)
            listener = nil
            done(result, code)
        end)
    return function()
        if listener then
            rc.off(listener)
            listener = nil
            rc.detachCheckpoint({callId = callId})
        end
    end
end

return flows
