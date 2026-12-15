-- Copy this project to a scratch directory, then run tools/install.py on that copy.
local Smoke = {}

function Smoke:init()
    local rc = require("revenuecat")
    assert(rc.isAvailable(), "Expected an Android or iOS build with JasperRevenueCat")
    assert(not rc.isConfigured())
    local target = rc.platform()
    assert(target == "android" or target == "ios")
    assert(rc.supports("purchasePackage"))
    assert(rc.supports("purchaseSubscriptionOption") == (target == "android"))
    assert(rc.supports("getPromotionalOffer") == (target == "ios"))
    local called = 0
    local token = rc.on("customerInfoUpdated", function() called = called + 1 end, self)
    rc.off(token)
    rc.getState({}, function(state, message, code)
        assert(state and not message and not code and state.platform == target and not state.isConfigured)
        rc.getCustomerInfo({}, function(result, err, errorCode)
            assert(result == nil and err and errorCode == "not_configured")
            assert(called == 0)
            local params = rc.packageParams({identifier = "coins", presentedOfferingContext = {
                offeringIdentifier = "shop", placementIdentifier = "reward",
                targetingContext = {revision = 42, ruleId = "launch"}
            }})
            params.placementIdentifier = "conflict"
            -- The Lua validator sends a local error through Native. No checkout or config.
            rc.purchasePackage(params, function(value, reason, failure)
                assert(value == nil and reason and failure == "bad_args")
                assert(not rc.isConfigured())
                print("[JasperRevenueCat] PASS " .. target .. " " .. state.frameworkVersion)
            end, {timeout = 5, owner = self})
        end, {timeout = 5, owner = self})
    end, {timeout = 5, owner = self})
end

return Smoke
