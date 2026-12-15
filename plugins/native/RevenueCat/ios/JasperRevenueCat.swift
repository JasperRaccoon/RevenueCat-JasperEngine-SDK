import Foundation
import UIKit
@_spi(Experimental) @_spi(Internal) import RevenueCat
@_spi(Internal) import PurchasesHybridCommon
import PurchasesHybridCommonUI

typealias RCArgs = [String: Any]
private typealias Hybrid = CommonFunctionality

enum RCArgumentError: Error { case invalid(String) }

extension Dictionary where Key == String, Value == Any {
    func rcText(_ key: String) throws -> String {
        guard let value = self[key] as? String, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { throw RCArgumentError.invalid(key) }
        return value
    }
    func rcOptional(_ key: String) throws -> String? {
        if self[key] == nil || self[key] is NSNull { return nil }
        return try rcText(key)
    }
    func rcObject(_ key: String) throws -> RCArgs {
        guard let data = self[key] as? RCArgs else { throw RCArgumentError.invalid(key) }
        return data
    }
    func rcFlag(_ key: String, _ fallback: Bool) throws -> Bool {
        guard let value = self[key] else { return fallback }
        guard let n = value as? NSNumber, CFGetTypeID(n) == CFBooleanGetTypeID() else {
            throw RCArgumentError.invalid(key)
        }
        return n.boolValue
    }
    func rcTimeout(_ key: String) throws -> TimeInterval? {
        guard let value = self[key] else { return nil }
        guard let n = value as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID(),
              n.doubleValue.isFinite, n.doubleValue > 0 else { throw RCArgumentError.invalid(key) }
        return n.doubleValue
    }
    func rcIDs() throws -> [String] {
        guard let ids = self["productIdentifiers"] as? [String], !ids.isEmpty, ids.allSatisfy({ !$0.isEmpty })
        else { throw RCArgumentError.invalid("productIdentifiers") }
        return ids
    }
}

func jasperRCEmit(_ event: String, _ data: Any? = nil) {
    JasperNative.emit("JasperRevenueCat", event: event, payload: data)
}

func jasperRCTransaction(_ raw: RCArgs) -> RCArgs {
    var tx = raw
    if let id = raw["transactionIdentifier"] as? String, !id.isEmpty {
        tx["deduplicationKey"] = "ios:transaction:" + id
    }
    return tx
}

// SwiftPM compiles RevenueCat with DEBUG in a Debug build. Some Jasper exports
// set DEBUG only in Clang for the game target. Prefer the SDK's own method even
// in that case, using a protocol default only if that SDK lacks the symbol.
private protocol JasperRCHealthChecking {
    func checkSDKHealth() async throws
}
#if !DEBUG
private extension JasperRCHealthChecking where Self: PurchasesDiagnostics {
    func checkSDKHealth() async throws { try await testSDKHealth() }
}
#endif
extension PurchasesDiagnostics: JasperRCHealthChecking {}

private enum JasperRCHealth {
    static var mode: String {
        guard JasperRCTestStoreAllowed() else { return "DISABLED" }
        #if DEBUG
        return "REPORT"
        #else
        return "CHECK_ONLY"
        #endif
    }

    static func check() async throws {
        let diagnostics: JasperRCHealthChecking = PurchasesDiagnostics.default
        try await diagnostics.checkSDKHealth()
    }

    #if DEBUG
    private static func product(_ value: PurchasesDiagnostics.ProductDiagnosticsPayload) -> RCArgs {
        var result: RCArgs = ["identifier": value.identifier, "status": String(describing: value.status),
                              "description": value.description]
        result["title"] = value.title
        return result
    }

    private static func offering(_ value: PurchasesDiagnostics.OfferingDiagnosticsPayload) -> RCArgs {
        let packages = value.packages.map { package -> RCArgs in
            var result: RCArgs = ["identifier": package.identifier, "status": String(describing: package.status),
                                  "description": package.description, "productIdentifier": package.productIdentifier]
            result["title"] = package.title
            result["productTitle"] = package.productTitle
            return result
        }
        return ["identifier": value.identifier, "status": String(describing: value.status), "packages": packages]
    }

    private static func issue(_ error: PurchasesDiagnostics.SDKHealthError) -> RCArgs {
        switch error {
        case .invalidAPIKey: return ["code": "invalidAPIKey"]
        case .noOfferings: return ["code": "noOfferings"]
        case .notAuthorizedToMakePayments: return ["code": "notAuthorizedToMakePayments"]
        case .invalidBundleId(let payload):
            var result: RCArgs = ["code": "invalidBundleId"]
            result["appBundleId"] = payload?.appBundleId
            result["sdkBundleId"] = payload?.sdkBundleId
            return result
        case .invalidProducts(let products): return ["code": "invalidProducts", "products": products.map(product)]
        case .offeringConfiguration(let items):
            return ["code": "offeringConfiguration", "offerings": items.map(offering)]
        // Never forward the underlying networking error or URL to the game.
        case .unknown: return ["code": "unknown"]
        @unknown default: return ["code": "unknown"]
        }
    }

    static func report() async -> RCArgs {
        let report = await PurchasesDiagnostics.default.healthReport()
        var result: RCArgs = ["products": report.products.map(product), "offerings": report.offerings.map(offering)]
        result["projectId"] = report.projectId
        result["appId"] = report.appId
        switch report.status {
        case .healthy(let warnings):
            result["status"] = "healthy"
            result["warnings"] = warnings.map(issue)
        case .unhealthy(let error):
            result["status"] = "unhealthy"
            result["error"] = issue(error)
        @unknown default: result["status"] = "unknown"
        }
        return result
    }
    #endif
}

final class JasperRCRequest {
    let method: String
    let args: RCArgs
    let call: JasperNativeCall
    private var done = false

    init(_ method: String, _ args: RCArgs, _ call: JasperNativeCall) {
        self.method = method
        self.args = args
        self.call = call
    }

    private func complete(_ value: Any?, _ code: String?, _ message: String?) {
        JasperNative.run(onMainThread: {
            guard !self.done else { return }
            self.done = true
            JasperRevenueCat.release(self)
            if code == nil, self.method.hasPrefix("purchase") || self.method == "completePromotedPurchase",
               var payload = value as? RCArgs, payload["transaction"] is RCArgs {
                payload["method"] = self.method
                payload["callId"] = self.call.callId
                jasperRCEmit("purchaseCompleted", payload)
            }
            guard !self.call.isCancelled else { return }
            if let code { self.call.reject(code, message: message) }
            else { self.call.resolve(value) }
        })
    }

    func finish(_ value: Any? = true) { complete(value, nil, nil) }
    func fail(_ code: String, _ message: String) { complete(nil, code, message) }

    static func bridgeErrorCode(_ nativeCode: Int, userCancelled: Bool) -> String {
        if userCancelled || nativeCode == RevenueCat.ErrorCode.purchaseCancelledError.rawValue { return "user_cancelled" }
        if nativeCode == RevenueCat.ErrorCode.paymentPendingError.rawValue { return "payment_pending" }
        return "rc_\(nativeCode)"
    }

    func fail(_ error: ErrorContainer) {
        let code = Self.bridgeErrorCode(error.code, userCancelled: error.info["userCancelled"] as? Bool == true)
        jasperRCEmit("purchasesError", ["method": method, "callId": call.callId, "code": code,
            "nativeCode": error.code, "readableErrorCode": error.info["readableErrorCode"] ?? NSNull()])
        fail(code, error.message)
    }

    func result(_ value: RCArgs?, _ error: ErrorContainer?) {
        if let error { return fail(error) }
        if var data = value, let tx = data["transaction"] as? RCArgs {
            data["transaction"] = jasperRCTransaction(tx)
            finish(data)
        } else { finish(value) }
    }

    func status(_ error: ErrorContainer?) {
        if let error { fail(error) } else { finish() }
    }
}

@objc(JasperRevenueCat) public final class JasperRevenueCat: NSObject, JasperNativePlugin, PurchasesDelegate {
    private static let instance = JasperRevenueCat()
    private static let bridgeVersion = "1.0.0"
    private static var originalLog: RevenueCat.LogHandler?
    private static weak var boundPurchases: Purchases?
    private static var exclusive: JasperRCRequest?
    private static let serialized: Set<String> = [
        "purchasePackage", "purchaseProduct", "completePromotedPurchase", "logIn", "logOut", "logInWithIdentity",
        "restorePurchases", "syncPurchases", "redeemWebPurchase", "presentPaywall", "presentPaywallIfNeeded",
        "presentCustomerCenter", "showManageSubscriptions", "spendVirtualCurrencies",
        "beginRefundRequestForProduct", "beginRefundRequestForEntitlement", "beginRefundRequestForActiveEntitlement",
        "recordPurchase", "showPaywallView", "showCustomerCenterView", "presentMultiSeatInvitationSheet",
        "setPurchasesAreCompletedBy"
    ]

    private var promoted = [String: StartPurchaseBlock]()
    public private(set) var shouldShowPriceConsent = true

    @objc public static func platform() -> String { "ios" }
    @objc public static func isConfigured() -> Bool { Purchases.isConfigured }

    static func release(_ request: JasperRCRequest) {
        if exclusive === request { exclusive = nil }
        if request.method == "presentCheckpoint" { JasperRCViews.releaseCheckpoint(request) }
    }

    @objc public static func dispatch(_ args: [Any], call: JasperNativeCall) {
        guard args.count == 2, let method = args[0] as? String, let params = args[1] as? RCArgs
        else { return call.reject("bad_args", message: "Expected method and options dictionary") }
        JasperNative.run(onMainThread: {
            guard !call.isCancelled else { return }
            let request = JasperRCRequest(method, params, call)
            if method == "presentCheckpoint" && exclusive != nil {
                return request.fail("busy", "Wait for the current transaction or presentation")
            }
            if JasperRCViews.checkpointActive && ["logIn", "logOut", "logInWithIdentity", "setPurchasesAreCompletedBy"].contains(method) {
                return request.fail("busy", "Finish or detach the checkpoint before changing account or purchase mode")
            }
            if JasperRCEmbedded.isVisible && ["logIn", "logOut", "logInWithIdentity", "presentPaywall",
                "presentPaywallIfNeeded", "presentCustomerCenter", "presentCheckpoint", "setPurchasesAreCompletedBy"].contains(method) {
                return request.fail("busy", "Dismiss the embedded RevenueCat view first")
            }
            if serialized.contains(method) {
                guard exclusive == nil else {
                    return request.fail("busy", "Another RevenueCat transaction, identity change or presentation is active")
                }
                exclusive = request
            }
            do { try execute(request) }
            catch RCArgumentError.invalid(let field) { request.fail("bad_args", "Invalid " + field) }
            catch { request.fail("exception", "RevenueCat operation failed") }
        })
    }

    public func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        jasperRCEmit("customerInfoUpdated", customerInfo.dictionary)
    }

    public func purchases(_ purchases: Purchases, readyForPromotedProduct product: StoreProduct,
                          purchase startPurchase: @escaping StartPurchaseBlock) {
        let requestID = UUID().uuidString
        promoted[requestID] = startPurchase
        jasperRCEmit("promotedPurchase", ["requestId": requestID, "productIdentifier": product.productIdentifier,
            "priceString": product.localizedPriceString, "title": product.localizedTitle])
    }

    private static func state() -> RCArgs {
        var result: RCArgs = ["platform": platform(), "version": bridgeVersion,
            "frameworkVersion": Purchases.frameworkVersion, "isConfigured": isConfigured(),
            "healthDiagnostics": JasperRCHealth.mode,
            "logLevel": String(describing: Purchases.logLevel).uppercased()]
        if isConfigured() {
            result["appUserID"] = Purchases.shared.appUserID
            result["isAnonymous"] = Purchases.shared.isAnonymous
            result["isSandbox"] = Purchases.shared.isSandbox
            result["adTrackingEnabled"] = Purchases.shared.adTracker.isEnabled
            result["preferredLocale"] = Purchases.shared.preferredLocaleOverride
            result["purchasesAreCompletedBy"] = Purchases.shared.purchasesAreCompletedBy == .myApp ? "MY_APP" : "REVENUECAT"
        }
        return result
    }

    private static func setup(_ r: JasperRCRequest, _ p: RCArgs) throws {
        guard !isConfigured() else { return r.fail("already_configured", "Use logIn or logOut to change user") }
        let key = try p.rcText("apiKey")
        guard (key.hasPrefix("appl_") || key.hasPrefix("test_")), key.count > 5,
              !key.contains(where: { $0.isWhitespace }) else { throw RCArgumentError.invalid("apiKey") }
        if key.hasPrefix("test_") && !JasperRCTestStoreAllowed() {
            return r.fail("test_store_disabled", "Test Store is for debug builds only")
        }
        let config = RevenueCat.Configuration.Builder(withAPIKey: key)
        if let user = try p.rcOptional("appUserID") { _ = config.with(appUserID: user) }
        if let suite = try p.rcOptional("userDefaultsSuiteName") {
            guard let defaults = UserDefaults(suiteName: suite) else { throw RCArgumentError.invalid("userDefaultsSuiteName") }
            _ = config.with(userDefaults: defaults)
        }
        let storeVersion: StoreKitVersion
        switch try p.rcOptional("storeKitVersion") {
        case "STOREKIT_1": storeVersion = .storeKit1
        case "STOREKIT_2": storeVersion = .storeKit2
        case nil, "DEFAULT": storeVersion = .default
        default: throw RCArgumentError.invalid("storeKitVersion")
        }
        let completion: PurchasesAreCompletedBy
        switch try p.rcOptional("purchasesAreCompletedBy") {
        case "MY_APP": completion = .myApp
        case nil, "REVENUECAT": completion = .revenueCat
        default: throw RCArgumentError.invalid("purchasesAreCompletedBy")
        }
        let collection: DeviceIdentifierCollectionMode
        switch try p.rcOptional("deviceIdentifierCollectionMode") {
        case nil, "MANUAL_ONLY": collection = .manualOnly
        case "AUTOMATIC": collection = .automatic
        case "FUNCTIONAL": collection = .functional
        default: throw RCArgumentError.invalid("deviceIdentifierCollectionMode")
        }
        switch try p.rcOptional("verificationMode") {
        case "DISABLED": _ = config.with(entitlementVerificationMode: .disabled)
        case "INFORMATIONAL": _ = config.with(entitlementVerificationMode: .informational)
        case nil: break
        default: throw RCArgumentError.invalid("verificationMode")
        }
        if let timeout = try p.rcTimeout("networkTimeout") { _ = config.with(networkTimeout: timeout) }
        if let timeout = try p.rcTimeout("storeKit1Timeout") { _ = config.with(storeKit1Timeout: timeout) }
        if let priority = try p.rcOptional("introEligibilityWarmupPriority") {
            let values: [String: TaskPriority] = ["BACKGROUND": .background, "UTILITY": .utility,
                "LOW": .low, "MEDIUM": .medium, "HIGH": .high, "USER_INITIATED": .userInitiated]
            guard let value = values[priority] else { throw RCArgumentError.invalid("introEligibilityWarmupPriority") }
            _ = config.with(introEligibilityWarmupPriority: value)
        }
        let iam = try p.rcFlag("iamEnabled", false)
        if let group = try p.rcOptional("keychainAccessGroup"), iam {
            _ = config.with(iamEnabled: true, keychainAccessGroup: group)
        } else { _ = config.with(iamEnabled: iam) }
        _ = try config.with(purchasesAreCompletedBy: completion, storeKitVersion: storeVersion)
            .with(deviceIdentifierCollectionMode: collection)
            .with(platformInfo: Purchases.PlatformInfo(flavor: "jasperengine", version: bridgeVersion))
            .with(preferredUILocaleOverride: p.rcOptional("preferredLocale"))
            .with(dangerousSettings: DangerousSettings(autoSyncPurchases: p.rcFlag("autoSyncPurchases", true)))
            .with(diagnosticsEnabled: p.rcFlag("diagnosticsEnabled", false))
            .with(showStoreMessagesAutomatically: p.rcFlag("shouldShowInAppMessagesAutomatically", true))
            .with(adTrackingEnabled: p.rcFlag("adTrackingEnabled", true))
            .with(useExternalPurchaseCustomLinks: p.rcFlag("useExternalPurchaseCustomLinks", false),
                  enableExternalPurchasesInSimulator: p.rcFlag("enableExternalPurchasesInSimulator", false))
        if let level = try p.rcOptional("logLevel") { Hybrid.setLogLevel(level) }
        instance.shouldShowPriceConsent = try p.rcFlag("shouldShowPriceConsent", true)
        bind(Purchases.configure(with: config.build()))
        if p["trackedEvents"] as? Bool == true { Hybrid.setTrackedEventListener { jasperRCEmit("trackedEvent", $0) } }
        r.finish(state())
    }

    // Native hosts can configure Purchases before Lua loads. Hybrid Common's
    // singleton is separate and traps on first use if it has not been bound.
    private static func bind(_ sdk: Purchases) {
        guard boundPurchases !== sdk else { return }
        Hybrid.sharedInstance = sdk
        boundPurchases = sdk
        if sdk.delegate == nil { sdk.delegate = instance }
    }

    private static func execute(_ r: JasperRCRequest) throws {
        if isConfigured() { bind(Purchases.shared) }
        let p = r.args
        switch r.method {
        case "_invalid": return r.fail("bad_args", try p.rcText("reason"))
        case "configure": return try setup(r, p)
        case "getState": return r.finish(state())
        case "getProxyURL": return r.finish(Hybrid.proxyURLString)
        case "setProxyURL":
            guard !isConfigured() else { return r.fail("already_configured", "Set proxy before configuration") }
            if let value = try p.rcOptional("url") {
                guard let url = URL(string: value), url.scheme == "https", url.host != nil, url.user == nil,
                      url.password == nil, !value.contains(where: { $0.isWhitespace })
                else { throw RCArgumentError.invalid("url") }
                Purchases.proxyURL = url
            } else { Purchases.proxyURL = nil }
            return r.finish()
        case "setLogLevel":
            Hybrid.setLogLevel(try p.rcText("level"))
            return r.finish()
        case "setVerboseLogs":
            Purchases.verboseLogs = try p.rcFlag("enabled", false)
            return r.finish()
        case "setLogHandler":
            if try p.rcFlag("enabled", false) {
                if originalLog == nil { originalLog = Purchases.logHandler }
                Hybrid.setLogHander { jasperRCEmit("log", $0) }
            } else if let previous = originalLog {
                Purchases.logHandler = previous
                originalLog = nil
            }
            return r.finish()
        case "canMakePayments":
            return r.finish(Hybrid.canMakePaymentsWithFeatures(p["features"] as? [Int] ?? []))
        case "setSimulatesAskToBuyInSandbox":
            Purchases.simulatesAskToBuyInSandbox = try p.rcFlag("enabled", false)
            return r.finish()
        default: break
        }
        if ["checkSDKHealth", "getSDKHealthReport"].contains(r.method) && !JasperRCTestStoreAllowed() {
            return r.fail("unsupported", "SDK health checks require Debug")
        }
        guard isConfigured() else { return r.fail("not_configured", "Call configure first") }
        // RevenueCatUI only invokes the app's custom logic in MY_APP mode.
        // A mismatch must never fall back to an SDK-initiated purchase.
        if ["showPaywallView", "presentPaywall", "presentPaywallIfNeeded"].contains(r.method) {
            let custom = try p.rcFlag("customPurchaseLogic", false)
            let own = Purchases.shared.purchasesAreCompletedBy == .myApp
            let footer = try p.rcFlag("footer", false)
            if custom != own || (custom && (r.method != "showPaywallView" || footer)) {
                return r.fail("purchase_mode_mismatch", "Custom paywalls require MY_APP and an embedded purchase handler")
            }
        }

        if ["logIn", "logOut", "logInWithIdentity"].contains(r.method) {
            MainActor.assumeIsolated { JasperRCStore.clearOffers() }
            instance.promoted.removeAll()
        }
        func attribute() throws -> String? {
            try p.rcFlag("clear", false) ? nil : p.rcText("value")
        }

        switch r.method {
        case "getAppUserID": return r.finish(Hybrid.appUserID)
        case "checkSDKHealth":
            Task { @MainActor in
                do {
                    try await JasperRCHealth.check()
                    r.finish()
                } catch {
                    r.fail("diagnostics_failed", "RevenueCat SDK health check failed")
                }
            }
            return
        case "getSDKHealthReport":
            #if DEBUG
            Task { @MainActor in r.finish(await JasperRCHealth.report()) }
            return
            #else
            return r.fail("unsupported", "Enable the Swift DEBUG condition in the Debug target")
            #endif
        case "isAnonymous": return r.finish(Hybrid.isAnonymous)
        case "isSandbox": return r.finish(Purchases.shared.isSandbox)
        case "logIn": return Hybrid.logIn(appUserID: try p.rcText("appUserID"), completion: r.result)
        case "logOut": return Hybrid.logOut(completion: r.result)
        case "logInWithIdentity": return Hybrid.logIn(identity: try p.rcObject("identity"), completion: r.result)
        case "getCurrentAccessToken": return r.finish(Hybrid.currentAccessToken)
        case "setAuthenticationListener":
            if try p.rcFlag("enabled", false) {
                Hybrid.setAuthenticationListener(onError: { jasperRCEmit("authenticationError", ["code": $0.code]) },
                    onAccessTokenUpdated: { jasperRCEmit("accessTokenUpdated", ["hasToken": $0 != nil]) })
            } else { Hybrid.removeAuthenticationListener() }
        case "getCustomerInfo":
            let policies: [String: CacheFetchPolicy] = ["CACHE_ONLY": .fromCacheOnly, "FETCH_CURRENT": .fetchCurrent,
                "NOT_STALE_CACHED_OR_CURRENT": .notStaleCachedOrFetched, "CACHED_OR_FETCHED": .cachedOrFetched]
            guard let policy = policies[try p.rcOptional("fetchPolicy") ?? "CACHED_OR_FETCHED"]
            else { throw RCArgumentError.invalid("fetchPolicy") }
            return Purchases.shared.getCustomerInfo(fetchPolicy: policy) { info, error in
                if let error { r.fail(ErrorContainer(error: error, extraPayload: [:])) }
                else { r.finish(info?.dictionary) }
            }
        case "invalidateCustomerInfoCache": Hybrid.invalidateCustomerInfoCache()
        case "getOfferings": return Hybrid.getOfferings(completion: r.result)
        case "getCachedOfferings":
            guard let cached = Purchases.shared.cachedOfferings else { return r.finish(nil) }
            var result: RCArgs = ["all": cached.all.mapValues { $0.dictionary }]
            result["current"] = cached.current?.dictionary
            return r.finish(result)
        case "getCurrentOfferingForPlacement":
            return Hybrid.getCurrentOffering(forPlacement: try p.rcText("placementIdentifier"), completion: r.result)
        case "syncAttributesAndOfferingsIfNeeded": return Hybrid.syncAttributesAndOfferingsIfNeeded(completion: r.result)
        case "getProducts": return Hybrid.getProductInfo(try p.rcIDs()) { r.finish($0) }
        case "purchasePackage", "purchaseProduct": return try buy(r)
        case "restorePurchases": return Hybrid.restorePurchases(completion: r.result)
        case "syncPurchases": return Hybrid.syncPurchases(completion: r.result)
        case "getStorefront": return Hybrid.getStorefront { r.finish($0) }
        case "getStorefrontLocale":
            guard #available(iOS 16.0, *) else { return r.fail("unsupported", "Storefront locale requires iOS 16") }
            return Purchases.shared.getStorefront { r.finish($0?.locale.identifier(.bcp47)) }
        case "checkTrialOrIntroductoryPriceEligibility":
            return Hybrid.checkTrialOrIntroductoryPriceEligibility(for: try p.rcIDs()) { r.finish($0) }
        case "showManageSubscriptions": return Hybrid.showManageSubscriptions(completion: r.status)
        case "showInAppMessages":
            guard #available(iOS 16.0, *) else { return r.fail("unsupported", "Store messages require iOS 16") }
            if let names = p["types"] as? [String] {
                let types: [String: NSNumber] = ["BILLING_ISSUES": 0, "PRICE_INCREASE_CONSENT": 1,
                    "GENERIC": 2, "WIN_BACK_OFFER": 3]
                let raw = names.compactMap { types[$0] }
                guard raw.count == names.count else { throw RCArgumentError.invalid("types") }
                return Hybrid.showStoreMessages(forRawValues: Set(raw)) { r.finish() }
            }
            return Hybrid.showStoreMessages { r.finish() }
        case "trackCustomPaywallImpression": Hybrid.trackCustomPaywallImpression(p)
        case "showPaywallView", "showCustomerCenterView", "setViewFrame", "dismissView", "resolvePaywallRequest",
             "resolvePaywallApproval":
            return try JasperRCEmbedded.execute(r)
        case "presentPaywall", "presentPaywallIfNeeded", "presentCustomerCenter", "presentCheckpoint",
             "completeCheckpointPaywall", "resolveCheckpointError", "detachCheckpoint":
            return try MainActor.assumeIsolated { try JasperRCViews.execute(r) }
        case "isWebPurchaseRedemptionURL": return r.finish(Hybrid.isWebPurchaseRedemptionURL(urlString: try p.rcText("url")))
        case "redeemWebPurchase": return Hybrid.redeemWebPurchase(urlString: try p.rcText("url"), completion: r.result)
        case "getVirtualCurrencies": return Hybrid.getVirtualCurrencies(completion: r.result)
        case "getCachedVirtualCurrencies": return r.finish(Hybrid.getCachedVirtualCurrencies())
        case "invalidateVirtualCurrenciesCache": Hybrid.invalidateVirtualCurrenciesCache()
        case "spendVirtualCurrencies":
            return try Hybrid.spendVirtualCurrencies(amounts: p.rcObject("amounts"), reference: p.rcOptional("reference"),
                                                       completion: r.result)
        case "overridePreferredLocale": Hybrid.overridePreferredLocale(try p.rcOptional("locale"))
        case "setPurchasesAreCompletedBy": Hybrid.setPurchasesAreCompletedBy(try p.rcText("value"))
        case "setAllowSharingStoreAccount": Hybrid.setAllowSharingStoreAccount(try p.rcFlag("enabled", false))
        case "getPromotionalOffer", "getEligiblePromotionalOffers", "getEligibleWinBackOffers",
             "getMultiSeatInfo", "presentMultiSeatInvitationSheet":
            Task { @MainActor in await JasperRCStore.execute(r) }
            return
        case "setAdTrackingEnabled": Purchases.shared.adTracker.isEnabled = try p.rcFlag("enabled", false)
        case "setTrackedEvents":
            if try p.rcFlag("enabled", false) {
                Hybrid.setTrackedEventListener { jasperRCEmit("trackedEvent", $0) }
            } else { Purchases.shared.eventsListener = nil }
        case "presentPaywallPreview":
            let url = try p.rcText("url")
            return MainActor.assumeIsolated { r.finish(Hybrid.presentPaywall(from: url)) }
        case "presentCodeRedemptionSheet": Hybrid.presentCodeRedemptionSheet()
        case "showPriceConsentIfNeeded": Purchases.shared.showPriceConsentIfNeeded()
        case "beginRefundRequestForProduct":
            return Hybrid.beginRefundRequest(productId: try p.rcText("productIdentifier"), completion: r.status)
        case "beginRefundRequestForEntitlement":
            return Hybrid.beginRefundRequest(entitlementId: try p.rcText("entitlementIdentifier"), completion: r.status)
        case "beginRefundRequestForActiveEntitlement": return Hybrid.beginRefundRequestForActiveEntitlement(completion: r.status)
        case "recordPurchase": return Hybrid.recordPurchase(productID: try p.rcText("productIdentifier"), completion: r.result)
        case "enableAdServicesAttributionTokenCollection": Hybrid.enableAdServicesAttributionTokenCollection()
        case "completePromotedPurchase":
            let proceed = try p.rcFlag("proceed", false)
            guard let start = instance.promoted.removeValue(forKey: try p.rcText("requestId"))
            else { return r.fail("expired", "Unknown or already handled promoted purchase") }
            if proceed { return Hybrid.makeDeferredPurchase(start, completion: r.result) }
            return r.finish(false)
        case "setAttributes":
            let attributes = try p.rcObject("attributes")
            guard attributes.values.allSatisfy({ $0 is String || $0 is NSNull })
            else { throw RCArgumentError.invalid("attributes") }
            Hybrid.setAttributes(attributes)
        case "getAttributesForCurrentUser": return r.finish(Hybrid.getAttributesForCurrentUser())
        case "collectDeviceIdentifiers": Hybrid.collectDeviceIdentifiers()
        case "setEmail": Hybrid.setEmail(try attribute())
        case "setPhoneNumber": Hybrid.setPhoneNumber(try attribute())
        case "setDisplayName": Hybrid.setDisplayName(try attribute())
        case "setPushToken": Hybrid.setPushToken(try attribute())
        case "setAdjustID": Hybrid.setAdjustID(try attribute())
        case "setAppsflyerID": Hybrid.setAppsflyerID(try attribute())
        case "setFBAnonymousID": Hybrid.setFBAnonymousID(try attribute())
        case "setMparticleID": Hybrid.setMparticleID(try attribute())
        case "setCleverTapID": Hybrid.setCleverTapID(try attribute())
        case "setKochavaDeviceID": Hybrid.setKochavaDeviceID(try attribute())
        case "setMixpanelDistinctID": Hybrid.setMixpanelDistinctID(try attribute())
        case "setFirebaseAppInstanceID": Hybrid.setFirebaseAppInstanceID(try attribute())
        case "setTenjinAnalyticsInstallationID": Hybrid.setTenjinAnalyticsInstallationID(try attribute())
        case "setOnesignalID": Hybrid.setOnesignalID(try attribute())
        case "setOnesignalUserID": Hybrid.setOnesignalUserID(try attribute())
        case "setAirshipChannelID": Hybrid.setAirshipChannelID(try attribute())
        case "setPostHogUserID": Hybrid.setPostHogUserID(try attribute())
        case "setAirbridgeDeviceID": Hybrid.setAirbridgeDeviceID(try attribute())
        case "setSingularDeviceID": Hybrid.setSingularDeviceID(try attribute())
        case "setSolarEngineDistinctID": Purchases.shared.attribution.setSolarEngineDistinctId(try attribute())
        case "setSolarEngineAccountID": Purchases.shared.attribution.setSolarEngineAccountId(try attribute())
        case "setSolarEngineVisitorID": Purchases.shared.attribution.setSolarEngineVisitorId(try attribute())
        case "setAmplitudeUserID": Purchases.shared.attribution.setAmplitudeUserID(try attribute())
        case "setAmplitudeDeviceID": Purchases.shared.attribution.setAmplitudeDeviceID(try attribute())
        case "setMediaSource": Hybrid.setMediaSource(try attribute())
        case "setCampaign": Hybrid.setCampaign(try attribute())
        case "setAdGroup": Hybrid.setAdGroup(try attribute())
        case "setAd": Hybrid.setAd(try attribute())
        case "setKeyword": Hybrid.setKeyword(try attribute())
        case "setCreative": Hybrid.setCreative(try attribute())
        case "setAppsFlyerConversionData": Hybrid.setAppsFlyerConversionData(try p.rcObject("data"))
        case "setAppstackAttributionParams": return Hybrid.setAppstackAttributionParams(try p.rcObject("data"), completion: r.result)
        case "trackAdDisplayed": Hybrid.trackAdDisplayed(try p.rcObject("data"))
        case "trackAdOpened": Hybrid.trackAdOpened(try p.rcObject("data"))
        case "trackAdRevenue": Hybrid.trackAdRevenue(try p.rcObject("data"))
        case "trackAdLoaded": Hybrid.trackAdLoaded(try p.rcObject("data"))
        case "trackAdFailedToLoad": Hybrid.trackAdFailedToLoad(try p.rcObject("data"))
        case "trackAdRewardEarnedUnverified": Hybrid.trackAdRewardEarnedUnverified(try p.rcObject("data"))
        case "trackRewardedAdPromptShown": Hybrid.trackRewardedAdPromptShown(try p.rcObject("data"))
        case "trackRewardedAdPromptAccepted": Hybrid.trackRewardedAdPromptAccepted(try p.rcObject("data"))
        case "getAdRewards": return Hybrid.getAdRewards(adUnitId: try p.rcText("adUnitId"), completion: r.result)
        case "generateRewardVerificationToken":
            return r.finish(Hybrid.generateRewardVerificationToken(impressionId: try p.rcText("impressionId")))
        case "pollRewardVerification":
            return Hybrid.pollRewardVerification(clientTransactionId: try p.rcText("clientTransactionId"),
                trackingMetadata: p["trackingMetadata"] as? RCArgs, completion: r.result)
        default: return r.fail("unsupported", "Operation unavailable on iOS")
        }
        r.finish()
    }

    private static func buy(_ r: JasperRCRequest) throws {
        let p = r.args
        let androidOnly = ["optionIdentifier", "googleOldProductId", "googleBasePlanId", "googleReplacementMode",
            "storeReplacementMode", "googleIsPersonalizedPrice", "addOnPackages", "addOnSubscriptionOptions",
            "addOnStoreProducts"]
        guard !androidOnly.contains(where: { p[$0] != nil })
        else { return r.fail("unsupported", "Android purchase options are unavailable on iOS") }
        if r.method == "purchasePackage" {
            _ = try p.rcText("packageIdentifier")
            _ = try p.rcObject("presentedOfferingContext").rcText("offeringIdentifier")
            guard p["productIdentifier"] == nil else { throw RCArgumentError.invalid("productIdentifier") }
        } else {
            _ = try p.rcText("productIdentifier")
            guard p["packageIdentifier"] == nil else { throw RCArgumentError.invalid("packageIdentifier") }
        }
        let offers = ["signedDiscountHandle", "signedDiscountTimestamp", "winBackOfferID", "introductoryOfferEligibilityJWS"]
        guard offers.filter({ p[$0] != nil }).count <= 1 else { throw RCArgumentError.invalid("offer") }
        if try p.rcOptional("winBackOfferID") != nil {
            guard #available(iOS 18.0, *) else { return r.fail("unsupported", "Win-back offers require iOS 18") }
        }
        Task { @MainActor in await JasperRCStore.execute(r) }
    }
}
