-- Only run inside tests/game/create.py's isolated project.
-- No connection to RevenueCat or to an external store is needed.
local Smoke = {}

function Smoke:init()
    local rc = require("revenuecat")
    assert(rc.isAvailable() and not rc.isConfigured())
    assert(Native.has("JasperRCFixture", "install"))
    local responses = require("Responses")
    assert(Native.call("JasperRCFixture", "install", responses) == true)
    local updates, dismissed, operations = 0, 0, 0
    local request = rc.request
    rc.request = function(...)
        operations = operations + 1
        return request(...)
    end
    local token = rc.on("customerInfoUpdated", function(info)
        assert(rc.hasEntitlement(info, "pro"))
        updates = updates + 1
    end, self)
    local window = rc.on("viewDismissed", function(event)
        assert(event.kind == "paywall" or event.kind == "customerCenter")
        dismissed = dismissed + 1
    end, self)
    local event
    local purchase = rc.on("purchaseCompleted", function(result)
        assert(not event and result.method == "purchasePackage")
        event = result
    end, self)
    local thread
    local function advance(...)
        local ok, failure = coroutine.resume(thread, ...)
        if not ok then error("[JasperRevenueCat] OFFLINE FAIL " .. tostring(failure)) end
    end
    local function invoke(name, params, expected)
        rc[name](params or {}, advance, {owner = self, timeout = name == "purchasePackage" and 90 or 20})
        local value, _, code = coroutine.yield()
        assert(code == expected, name .. " returned " .. tostring(code))
        return value
    end
    local function checkSave(info, receipt)
        local wallet = require("wallet")
        wallet.daily("rc_offline_bonus", "pro", 5, info, advance)
        local balance, problem = coroutine.yield()
        assert(balance == 5 and not problem, "daily bonus")
        wallet.daily("rc_offline_bonus", "pro", 5, info, advance)
        local again, _, applied = coroutine.yield()
        assert(again == 5 and applied == false, "repeat daily bonus")
        assert(receipt.transaction.productIdentifier == "gold" and receipt.transaction.transactionIdentifier)
        local key = rc.transactionKey(receipt)
        assert(key and event and rc.transactionKey(event) == key, "event vs callback ID")
        local slot = "rc_offline_store"
        local before = SaveGame.read(slot)
        local expected = (before and before.balance or 0) + 99
        -- Both notifications may arrive in the same frame. Queue both writes before
        -- waiting for the first completion, then replay once after the save lands.
        local writes, grants = 0, 0
        local function saved(coins, err, applied)
            assert(coins == expected and not err, "deduplicated coins")
            writes = writes + 1
            if applied then grants = grants + 1 end
            if writes == 2 then advance() end
        end
        wallet.credit(slot, {gold = 99}, event, saved)
        wallet.credit(slot, {gold = 99}, receipt, saved)
        coroutine.yield()
        assert(writes == 2 and grants == 1, "same-frame double grant")
        wallet.credit(slot, {gold = 99}, receipt, advance)
        local coins, err, applied = coroutine.yield()
        assert(coins == expected and not err and applied == false, "replay after save")
    end
    local function checkConfig()
        local rewards = invoke("getAdRewards", {adUnitId = "local-reward"})
        assert(rewards and rewards.reward.code == "GOLD" and rewards.reward.amount == 7, "reward config")
        assert(rewards.moreRewards[1].durationSeconds == 3600, "configured entitlement")
        local noop = invoke("presentCheckpoint", {identifier = "offline-noop"})
        assert(noop.customer and noop.flow == nil, "checkpoint without a matching rule")
        local shown, errors, replies, presentation, problem = 0, 0, 0, nil, nil
        local function accepted(result, _, code)
            assert(result == true and not code, "checkpoint reply")
            replies = replies + 1
        end
        local presenter = rc.on("checkpointPaywallRequested", function(event)
            assert(event.params.offering.identifier == "store" and event.params.customVariables.count == 3)
            assert(event.params.checkpointIdentifier == "offline-shop")
            presentation = event.requestId
            shown = shown + 1
            if event.callId == "keep" then
                rc.detachCheckpoint({callId = event.callId, activePaywallRequestId = event.requestId}, accepted)
            else
                local result = event.callId == "back" and "NAVIGATED_BACK" or "CLOSED"
                rc.completeCheckpointPaywall({requestId = event.requestId, result = result}, accepted)
            end
        end, self)
        local dialog = rc.on("checkpointErrorRequested", function(event)
            errors = errors + 1
            problem = event.requestId
            rc.resolveCheckpointError({requestId = event.requestId, outcome = {type = "suppress"}}, accepted)
        end, self)
        local params = {identifier = "offline-shop", callId = "local-checkpoint",
            useCustomPaywallPresenter = true, customVariables = {count = 3}, hasErrorDialogFactory = true}
        local matched = invoke("presentCheckpoint", params)
        assert(matched.customer and shown == 1 and errors == 0, "checkpoint presenter")
        invoke("completeCheckpointPaywall", {requestId = presentation, result = "CLOSED"}, "expired")
        params.callId = "back"
        invoke("presentCheckpoint", params, "checkpoint_back")
        params.callId = "keep"
        invoke("presentCheckpoint", params, "detached")
        assert(shown == 3 and errors == 0, "back and detach")
        invoke("completeCheckpointPaywall", {requestId = presentation, result = "NAVIGATED_BACK"})
        invoke("completeCheckpointPaywall", {requestId = presentation, result = "CLOSED"}, "expired")
        params.callId = "problem"
        params.identifier = "offline-unavailable"
        invoke("presentCheckpoint", params, "checkpoint_unavailable")
        assert(errors == 1 and problem, "checkpoint error dialog")
        invoke("resolveCheckpointError", {requestId = problem}, "expired")
        assert(replies == 4, "checkpoint completions")
        rc.off(presenter)
        rc.off(dialog)
        -- Let a real NativeCall time out while the app-owned offer is outstanding.
        local arrived, blocked = false, false
        presenter = rc.on("checkpointPaywallRequested", function(event)
            arrived = true
            presentation = event.requestId
            rc.logOut(function(_, _, code) blocked = code == "busy" end)
        end, self)
        params.identifier, params.callId = "offline-shop", "expire"
        rc.presentCheckpoint(params, advance, {owner = self, timeout = 2})
        local _, _, failure = coroutine.yield()
        assert(failure == "timeout" and arrived and blocked, "checkpoint timeout and account lock")
        rc.off(presenter)
        -- The bridge notices cancellation on its next native lifecycle check.
        Timer.after(1.5, function() advance() end, {owner = self, clock = "real"})
        coroutine.yield()
        invoke("completeCheckpointPaywall", {requestId = presentation, result = "CLOSED"}, "expired")
        invoke("presentCheckpoint", {identifier = "offline-noop"})
    end
    thread = coroutine.create(function()
        local platform = rc.platform()
        invoke("setProxyURL", {url = "https://offline.invalid"})
        local state = invoke("configure", {apiKey = "test_OFFLINE_FIXTURE", appUserID = "offline-player",
            adTrackingEnabled = false, logLevel = "ERROR", verificationMode = "DISABLED",
            shouldShowInAppMessagesAutomatically = false})
        assert(rc.isConfigured() and state.platform == platform)
        invoke("configure", {apiKey = "test_OFFLINE_FIXTURE"}, "already_configured")
        assert(invoke("getState").appUserID == state.appUserID)
        assert(type(invoke("canMakePayments", {features = {0, 1}})) == "boolean")
        invoke("setAttributes", {attributes = {fixture = "temporary"}})
        invoke("setAttributes", {attributes = {fixture = Json.null}})
        local info = invoke("getCustomerInfo", {fetchPolicy = "FETCH_CURRENT"})
        assert(info.requestDateMillis == 1767225600000 and rc.hasEntitlement(info, "pro"))
        assert(invoke("getCurrentOfferingForPlacement", {placementIdentifier = "hidden"}) == nil)
        local offer = invoke("getCurrentOfferingForPlacement", {placementIdentifier = "reward-shop"})
        local pkg = offer.availablePackages[1]
        local params = rc.packageParams(pkg)
        assert(offer.metadata.tokens == 99 and pkg.product.identifier == "gold")
        assert(params.presentedOfferingContext.placementIdentifier == "reward-shop")
        assert(params.presentedOfferingContext.targetingContext.revision == 42)
        assert(params.expectedProductIdentifier == "gold")
        params.expectedProductIdentifier = "changed"
        invoke("purchasePackage", params, "product_unavailable")
        params.offeringIdentifier = "other"
        invoke("purchasePackage", params, "bad_args")
        local products = invoke("getProducts", {productIdentifiers = {"gold"}, type = "INAPP"})
        assert(products[1].identifier == "gold" and products[1].priceString ~= "")
        local enabled, delivered, deliveredKey, decide = false, 0, nil, nil
        local store = require("store").new({
            appUserID = state.appUserID,
            entitlement = "pro",
            authorize = function(package, buyer, respond)
                assert(package.identifier == pkg.identifier and buyer == state.appUserID)
                decide = respond
            end,
            onPurchase = function(purchase, buyer)
                assert(buyer == state.appUserID)
                delivered, deliveredKey = delivered + 1, rc.transactionKey(purchase)
            end
        }, function(active) enabled = active end)
        store:start(advance)
        local firstInfo, startError = coroutine.yield()
        assert(firstInfo and not startError and enabled, "store reentry")
        store:shop("reward-shop", advance)
        local rows, shopError = coroutine.yield()
        assert(not shopError and rows[1].package.identifier == pkg.identifier, "store rows")
        local before, denied = operations, false
        store:buy(rows[1], function(_, code) denied = code == "approval_denied" end)
        decide(false)
        decide(true)
        assert(denied and operations == before, "approval denied before purchase")
        print("[JasperRevenueCat] OFFLINE waiting for Test Store")
        store:buy(rows[1], advance)
        decide(true)
        decide(true)
        assert(operations == before + 1, "single approval")
        local result, purchaseError, account = coroutine.yield()
        assert(result and not purchaseError and account == state.appUserID, "store purchase")
        assert(delivered == 1 and deliveredKey == rc.transactionKey(result), "controller fulfillment")
        store:close()
        assert(Native.call("JasperRCFixture", "attributed") == true, "attribution on receipt")
        assert(invoke("getVirtualCurrencies").all.GOLD.balance == 170)
        checkSave(info, result)
        checkConfig()
        invoke("spendVirtualCurrencies", {amounts = {GOLD = 1}}, "rc_24")
        local verification = invoke("generateRewardVerificationToken", {impressionId = "fixture"})
        assert(verification.clientTransactionId and verification.customData)
        local reward = invoke("pollRewardVerification", {clientTransactionId = verification.clientTransactionId})
        assert(reward.failed == false and reward.reward.code == "GOLD" and reward.reward.amount == 3)
        assert(reward.moreRewards[1].identifier == "pro" and invoke("getState").adTrackingEnabled == false)
        local link = {url = "fixture://redeem_web_purchase?redemption_token=offline"}
        assert(invoke("isWebPurchaseRedemptionURL", link) == true)
        local redeemed = invoke("redeemWebPurchase", link)
        assert(redeemed.result == "SUCCESS" and rc.hasEntitlement(redeemed.customerInfo, "pro"))
        local gated = rc.paywallParams(offer, "pro")
        assert(invoke("presentPaywallIfNeeded", gated).result == "NOT_PRESENTED")
        local embedded = rc.paywallParams(offer)
        embedded.customVariables = {title = "Game fixture", size = 2, enabled = true}
        assert(invoke("showPaywallView", embedded).kind == "paywall")
        invoke("logOut", {}, "busy")
        invoke("setViewFrame", {frame = {x = 0.1, y = 0.1, width = 0.8, height = 0.8}})
        assert(invoke("dismissView"))
        assert(invoke("showCustomerCenterView").kind == "customerCenter")
        assert(invoke("dismissView"))
        assert(rc.hasEntitlement(invoke("restorePurchases"), "pro"))
        assert(rc.hasEntitlement(invoke("logIn", {appUserID = "offline-second"}).customerInfo, "pro"))
        assert(invoke("getAppUserID") == "offline-second")
        invoke("logOut")
        assert(invoke("isAnonymous"))
        if platform == "ios" then
            assert(invoke("checkSDKHealth") == true, "modern SDK health check")
            if state.healthDiagnostics == "REPORT" then
                local report = invoke("getSDKHealthReport")
                assert(report.status == "healthy" and report.warnings[1].code == "invalidProducts")
                assert(report.offerings[1].packages[1].productIdentifier == "pass")
            else
                assert(state.healthDiagnostics == "CHECK_ONLY")
                invoke("getSDKHealthReport", {}, "unsupported")
            end
            -- The legacy diagnostics endpoint would not detect this simulated
            -- bundle mismatch. Check modern SDK dispatch even with Clang-only DEBUG.
            invoke("logIn", {appUserID = "offline-invalid-app"})
            invoke("checkSDKHealth", {}, "diagnostics_failed")
        end
        assert(updates > 0 and dismissed == 2, "native events")
        rc.off(token)
        rc.off(window)
        rc.off(purchase)
        rc.request = request
        print("[JasperRevenueCat] OFFLINE PASS " .. platform .. " " .. operations .. " operations + SaveGame")
        if platform == "ios" then assert(Native.call("JasperRCFixture", "passed") == true) end
    end)
    advance()
end

return Smoke
