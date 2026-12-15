@file:OptIn(com.revenuecat.purchases.InternalRevenueCatAPI::class,
    com.revenuecat.purchases.ExperimentalPreviewRevenueCatPurchasesAPI::class)
@file:Suppress("DEPRECATION", "UNCHECKED_CAST")

package dev.jasper.revenuecat

import android.app.Activity
import android.content.pm.ApplicationInfo
import com.jaspergameengine.bridge.JasperNative
import com.jaspergameengine.bridge.NativeCall
import com.revenuecat.purchases.*
import com.revenuecat.purchases.common.PlatformInfo
import com.revenuecat.purchases.galaxy.GalaxyBillingMode
import com.revenuecat.purchases.hybridcommon.*
import com.revenuecat.purchases.hybridcommon.mappers.map
import com.revenuecat.purchases.hybridcommon.mappers.mapAsync
import com.revenuecat.purchases.interfaces.ManageSubscriptionsCallback
import com.revenuecat.purchases.interfaces.ReceiveCustomerInfoCallback
import com.revenuecat.purchases.interfaces.GetStorefrontLocaleCallback
import com.revenuecat.purchases.models.InAppMessageType
import java.net.URI
import java.security.MessageDigest

internal typealias Params = Map<String, Any?>

internal fun Params.text(key: String) = (this[key] as? String)?.takeIf { it.isNotBlank() }
    ?: throw IllegalArgumentException("Expected a non-empty string for $key")

internal fun Params.optional(key: String): String? =
    if (this[key] == null) null else text(key)

internal fun Params.flag(key: String): Boolean? =
    if (this[key] == null) null else this[key] as? Boolean
        ?: throw IllegalArgumentException("Expected a boolean for $key")

internal fun Params.fields(key: String): Params = this[key] as? Params
    ?: throw IllegalArgumentException("Expected a dictionary for $key")

// Jasper decodes JSON integers as Long. Hybrid Common accepts only Int or Double
// for a targeting revision and otherwise silently drops the entire targeting rule.
private fun Params.normalizeContext(): Params {
    val context = this["presentedOfferingContext"] as? Params ?: return this
    val target = context["targetingContext"] as? Params ?: return this
    target.text("ruleId")
    val n = requireNotNull(target["revision"] as? Number)
    require(n.toInt() >= 0 && n.toDouble() == n.toInt().toDouble())
    return this + ("presentedOfferingContext" to
        (context + ("targetingContext" to (target + ("revision" to n.toInt())))))
}

private fun Params.strings(key: String) = (this[key] as? List<*>)?.map {
    require(it is String && it.isNotBlank()) { "Invalid entry in $key" }
    it
}?.takeIf { it.isNotEmpty() } ?: throw IllegalArgumentException("Expected a non-empty array for $key")

internal fun emit(event: String, data: Any?) = JasperNative.emit("JasperRevenueCat", event, data)

internal fun bridgeErrorCode(nativeCode: Int, userCancelled: Boolean) = when {
    userCancelled || nativeCode == PurchasesErrorCode.PurchaseCancelledError.code -> "user_cancelled"
    nativeCode == PurchasesErrorCode.PaymentPendingError.code -> "payment_pending"
    else -> "rc_$nativeCode"
}

// Google orderId is nullable. Never generate an ID from the wall clock or SKU.
// The raw token, signature and receipt do not leave native code by default.
internal fun transaction(raw: Params, includeStoreDetails: Boolean = false): Params {
    val result = raw.toMutableMap()
    val token = (raw["purchaseToken"] as? String)?.takeIf { it.isNotBlank() }
    val id = (raw["transactionIdentifier"] as? String)?.takeIf { it.isNotBlank() }
    if (token != null) {
        val digest = MessageDigest.getInstance("SHA-256").digest(token.toByteArray())
        result["deduplicationKey"] = "android:token:" + digest.joinToString("") { "%02x".format(it) }
    } else if (id != null && result["deduplicationKey"] == null) {
        result["deduplicationKey"] = "android:order:$id"
    }
    if (!includeStoreDetails) {
        result.keys.removeAll(setOf("purchaseToken", "signature", "originalJson"))
        // Hybrid Common uses the Amazon receipt ID as transactionIdentifier.
        // Keep only its digest unless the caller explicitly requests store details.
        if (token != null && id == token && Purchases.isConfigured && Purchases.sharedInstance.store == Store.AMAZON) {
            result.remove("transactionIdentifier")
        }
    }
    return result
}

internal class RCRequest(val method: String, val args: Params, val call: NativeCall) : OnResult {
    private var done = false
    val activity: Activity get() = JasperNative.getActivity()?.takeUnless { it.isFinishing || it.isDestroyed }
        ?: throw IllegalStateException("No foreground game activity")

    fun finish(value: Any? = true) = complete(value, null, null)
    fun fail(code: String, message: String) = complete(null, message, code)

    private fun complete(value: Any?, message: String?, code: String?) {
        JasperNative.runOnUiThread {
            if (done) return@runOnUiThread
            done = true
            JasperRevenueCat.release(this)
            // A store transaction may finish after the shop script is gone.
            // Keep the app-level event independent of the NativeCall owner.
            if (code == null && method.startsWith("purchase") && value is Map<*, *>) {
                val tx = value["transaction"] as? Params
                if (tx != null) emit("purchaseCompleted", mapOf("method" to method, "callId" to call.id,
                    "transaction" to transaction(tx),
                    "customerInfo" to value["customerInfo"],
                    "productIdentifier" to tx["productIdentifier"]))
            }
            if (!call.isCancelled) {
                if (code != null) call.reject(code, message) else call.resolve(value)
            }
        }
    }

    override fun onReceived(map: Params) {
        val tx = map["transaction"] as? Params
        if (tx == null) finish(map)
        else finish(map + ("transaction" to transaction(tx, args["includeStoreDetails"] == true)))
    }

    override fun onError(error: ErrorContainer) {
        val code = bridgeErrorCode(error.code, error.info["userCancelled"] == true)
        emit("purchasesError", mapOf("method" to method, "callId" to call.id,
            "code" to code, "nativeCode" to error.code, "readableErrorCode" to error.info["readableErrorCode"]))
        fail(code, error.message)
    }

    val nullable = object : OnNullableResult {
        override fun onReceived(map: Params?) = finish(map)
        override fun onError(error: ErrorContainer) = this@RCRequest.onError(error)
    }
    val products = object : OnResultList {
        override fun onReceived(map: List<Params>) = finish(map)
        override fun onError(error: ErrorContainer) = this@RCRequest.onError(error)
    }
    val boolean = object : OnResultAny<Boolean> {
        override fun onReceived(result: Boolean) = finish(result)
        override fun onError(errorContainer: ErrorContainer?) {
            if (errorContainer != null) this@RCRequest.onError(errorContainer)
            else fail("unknown", "RevenueCat did not return an error code")
        }
    }
}

object JasperRevenueCat {
    private const val VERSION = "1.0.0"
    private val sdk get() = Purchases.sharedInstance
    private var exclusive: RCRequest? = null
    private val serialized = setOf("purchasePackage", "purchaseProduct", "purchaseSubscriptionOption",
        "logIn", "logOut", "logInWithIdentity", "restorePurchases", "syncPurchases", "redeemWebPurchase",
        "presentPaywall", "presentPaywallIfNeeded", "presentCustomerCenter",
        "showManageSubscriptions", "spendVirtualCurrencies", "syncAmazonPurchase", "showPaywallView", "showCustomerCenterView",
        "setPurchasesAreCompletedBy")

    @JvmStatic fun platform() = "android"
    @JvmStatic fun isConfigured() = Purchases.isConfigured

    internal fun release(request: RCRequest) {
        if (exclusive === request) exclusive = null
        if (request.method == "presentCheckpoint") RCViews.releaseCheckpoint(request)
    }

    @JvmStatic fun dispatch(method: String, params: Params, call: NativeCall) {
        JasperNative.runOnUiThread {
            if (call.isCancelled) return@runOnUiThread
            val normalized = try { params.normalizeContext() } catch (e: IllegalArgumentException) {
                call.reject("bad_args", "Invalid targeting context")
                return@runOnUiThread
            }
            val request = RCRequest(method, normalized, call)
            try {
                if (method == "presentCheckpoint" && exclusive != null) {
                    request.fail("busy", "Wait for the current transaction or presentation")
                    return@runOnUiThread
                }
                if (RCViews.checkpointActive && method in setOf("logIn", "logOut", "logInWithIdentity", "setPurchasesAreCompletedBy")) {
                    request.fail("busy", "Finish or detach the checkpoint before changing account or purchase mode")
                    return@runOnUiThread
                }
                if (RCEmbedded.isVisible && method in setOf("logIn", "logOut", "logInWithIdentity", "presentPaywall",
                        "presentPaywallIfNeeded", "presentCustomerCenter", "presentCheckpoint", "setPurchasesAreCompletedBy")) {
                    request.fail("busy", "Dismiss the embedded RevenueCat view first")
                    return@runOnUiThread
                }
                if (method in serialized) {
                    if (exclusive != null) {
                        request.fail("busy", "Another RevenueCat transaction, identity change or presentation is active")
                        return@runOnUiThread
                    }
                    exclusive = request
                }
                execute(request)
            } catch (e: IllegalArgumentException) {
                request.fail("bad_args", "Invalid arguments for $method")
            } catch (e: IllegalStateException) {
                request.fail("not_ready", "RevenueCat or game activity not ready for $method")
            } catch (e: Exception) {
                request.fail("exception", "RevenueCat $method failed (" + e.javaClass.simpleName + ")")
            }
        }
    }

    private fun state(): Params = mapOf("platform" to platform(), "version" to VERSION,
        "frameworkVersion" to Purchases.frameworkVersion, "isConfigured" to isConfigured(),
        "appUserID" to if (isConfigured()) sdk.appUserID else null,
        "isAnonymous" to if (isConfigured()) sdk.isAnonymous else null,
        "store" to if (isConfigured()) sdk.store.name else null,
        "logLevel" to Purchases.logLevel.name,
        "adTrackingEnabled" to if (isConfigured()) sdk.adTracker.isEnabled else null,
        "preferredLocale" to if (isConfigured()) sdk.preferredUILocaleOverride else null,
        "purchasesAreCompletedBy" to if (isConfigured()) sdk.purchasesAreCompletedBy.name else null)

    private fun setup(r: RCRequest, p: Params) {
        if (isConfigured()) return r.fail("already_configured", "Use logIn or logOut to change user")
        val key = p.text("apiKey")
        require(key.length > 5 && key.none { it.isWhitespace() })
        val store = when (p.optional("store") ?: "PLAY_STORE") {
            "PLAY_STORE" -> Store.PLAY_STORE
            "AMAZON" -> Store.AMAZON
            "GALAXY" -> Store.GALAXY
            else -> return r.fail("bad_args", "Invalid Android store")
        }
        if (key.startsWith("test_") && (r.activity.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) == 0) {
            return r.fail("test_store_disabled", "Test Store is for debug builds only")
        }
        require(key.startsWith("test_") || key.startsWith(when (store) {
            Store.AMAZON -> "amzn_"
            Store.GALAXY -> "galx_"
            else -> "goog_"
        })) { "Use a public SDK key for this store" }
        if (store == Store.GALAXY && runCatching { Class.forName("com.revenuecat.purchases.galaxy.GalaxyBillingWrapper") }.isFailure)
            return r.fail("missing_dependency", "Add purchases-hybrid-common-store-galaxy for Galaxy Store")
        p.optional("logLevel")?.let { setLogLevel(LogLevel.valueOf(it).name) }
        val collection = when (p.optional("deviceIdentifierCollectionMode")) {
            "AUTOMATIC" -> DeviceIdentifierCollectionMode.AUTOMATIC
            null, "MANUAL_ONLY", "FUNCTIONAL" -> DeviceIdentifierCollectionMode.MANUAL_ONLY
            else -> throw IllegalArgumentException("Invalid device identifier collection mode")
        }
        val config = PurchasesConfiguration.Builder(r.activity.applicationContext, key)
            .appUserID(p.optional("appUserID"))
            .store(store)
            .deviceIdentifierCollectionMode(collection)
            .dangerousSettings(DangerousSettings(autoSyncPurchases = p.flag("autoSyncPurchases") ?: true))
            .adTrackingEnabled(p.flag("adTrackingEnabled") ?: true)
        p.optional("purchasesAreCompletedBy")?.let { config.purchasesAreCompletedBy(PurchasesAreCompletedBy.valueOf(it)) }
        p.flag("shouldShowInAppMessagesAutomatically")?.let { config.showInAppMessagesAutomatically(it) }
        p.optional("verificationMode")?.let { config.entitlementVerificationMode(EntitlementVerificationMode.valueOf(it)) }
        p.flag("pendingTransactionsForPrepaidPlansEnabled")?.let { config.pendingTransactionsForPrepaidPlansEnabled(it) }
        p.flag("diagnosticsEnabled")?.let { config.diagnosticsEnabled(it) }
        p.optional("preferredLocale")?.let { config.preferredUILocaleOverride(it) }
        if (store == Store.GALAXY) config.galaxyBillingMode(when (p.optional("galaxyBillingMode")) {
            "TEST" -> GalaxyBillingMode.TEST
            "ALWAYS_FAIL" -> GalaxyBillingMode.ALWAYS_FAIL
            null, "PRODUCTION" -> GalaxyBillingMode.PRODUCTION
            else -> throw IllegalArgumentException("Invalid Galaxy billing mode")
        })
        p.flag("iamEnabled")?.let { config.iamEnabled(it) }
        Purchases.platformInfo = PlatformInfo("jasperengine", VERSION)
        Purchases.configure(config.build())
        sdk.updatedCustomerInfoListener = com.revenuecat.purchases.interfaces.UpdatedCustomerInfoListener { info ->
            info.mapAsync { emit("customerInfoUpdated", it) }
        }
        if (p["trackedEvents"] == true) setTrackedEventListener { emit("trackedEvent", it) }
        if (p["debugEvents"] == true) setDebugEventListener { emit("debugEvent", it) }
        r.finish(state())
    }

    private var originalLog: LogHandler? = null

    private fun execute(r: RCRequest) {
        val p = r.args
        val method = r.method
        when (method) {
            "_invalid" -> return r.fail("bad_args", p.text("reason"))
            "configure" -> return setup(r, p)
            "getState" -> return r.finish(state())
            "getProxyURL" -> return r.finish(Purchases.proxyURL?.toString())
            "setProxyURL" -> {
                if (isConfigured()) return r.fail("already_configured", "Set proxy before configuration")
                val url = p.optional("url")
                require(url == null || URI(url).let { it.scheme == "https" && it.host != null && it.userInfo == null })
                setProxyURLString(url)
                return r.finish()
            }
            "setLogLevel" -> {
                setLogLevel(LogLevel.valueOf(p.text("level")).name)
                return r.finish()
            }
            "setLogHandler" -> {
                if (p.flag("enabled") == true) {
                    if (originalLog == null) originalLog = Purchases.logHandler
                    setLogHandler { emit("log", it) }
                } else {
                    originalLog?.let { Purchases.logHandler = it }
                    originalLog = null
                }
                return r.finish()
            }
            "canMakePayments" -> {
                val features = (p["features"] as? List<*>)?.map { (it as Number).toInt() }.orEmpty()
                return canMakePayments(r.activity, features, r.boolean)
            }
        }
        if (!isConfigured()) return r.fail("not_configured", "Call configure first")
        // The native paywall ignores a custom handler in REVENUECAT mode and
        // starts its own purchase instead. Never silently change who charges.
        if (method == "showPaywallView" || method == "presentPaywall" || method == "presentPaywallIfNeeded") {
            val custom = p.flag("customPurchaseLogic") == true
            val own = sdk.purchasesAreCompletedBy == PurchasesAreCompletedBy.MY_APP
            if (custom != own || (custom && (method != "showPaywallView" || p.flag("footer") == true)))
                return r.fail("purchase_mode_mismatch", "Custom paywalls require MY_APP and an embedded purchase handler")
        }
        when (method) {
            "getAppUserID" -> return r.finish(sdk.appUserID)
            "isAnonymous" -> return r.finish(sdk.isAnonymous)
            "logIn" -> return logIn(p.text("appUserID"), r)
            "logOut" -> return logOut(r)
            "logInWithIdentity" -> return logInWithIdentity(p.fields("identity"), r)
            "getCurrentAccessToken" -> return r.finish(getCurrentAccessToken())
            "setAuthenticationListener" -> if (p.flag("enabled") == true) {
                setAuthenticationListener({ emit("authenticationError", mapOf("code" to it.code)) },
                    { emit("accessTokenUpdated", mapOf("hasToken" to (it != null))) })
            } else removeAuthenticationListener()
            "getCustomerInfo" -> return sdk.getCustomerInfo(
                p.optional("fetchPolicy")?.let { CacheFetchPolicy.valueOf(it) } ?: CacheFetchPolicy.default(),
                object : ReceiveCustomerInfoCallback {
                    override fun onReceived(customerInfo: CustomerInfo) = customerInfo.mapAsync { r.finish(it) }
                    override fun onError(error: PurchasesError) = r.onError(error.map())
                })
            "invalidateCustomerInfoCache" -> invalidateCustomerInfoCache()
            "getOfferings" -> return getOfferings(r)
            "getCurrentOfferingForPlacement" -> return getCurrentOfferingForPlacement(p.text("placementIdentifier"), r.nullable)
            "syncAttributesAndOfferingsIfNeeded" -> return syncAttributesAndOfferingsIfNeeded(r)
            "getProducts" -> return getProductInfo(p.strings("productIdentifiers"), productType(p), r.products)
            "purchasePackage", "purchaseProduct", "purchaseSubscriptionOption" -> return buy(r)
            "restorePurchases" -> return restorePurchases(r)
            "syncPurchases" -> return syncPurchases(r)
            "getStorefront" -> return getStorefront { r.finish(it) }
            "getStorefrontLocale" -> return sdk.getStorefrontLocale(object : GetStorefrontLocaleCallback {
                override fun onReceived(storefrontLocale: java.util.Locale) = r.finish(storefrontLocale.toLanguageTag())
                override fun onError(error: PurchasesError) = r.onError(error.map())
            })
            "checkTrialOrIntroductoryPriceEligibility" ->
                return r.finish(checkTrialOrIntroductoryPriceEligibility(p.strings("productIdentifiers")))
            "showManageSubscriptions" -> return sdk.showManageSubscriptions(r.activity, object : ManageSubscriptionsCallback {
                override fun onSuccess() = r.finish()
                override fun onError(error: PurchasesError) = r.onError(error.map())
            })
            "showInAppMessages" -> showInAppMessagesIfNeeded(r.activity,
                if (p["types"] == null) null else p.strings("types").map { InAppMessageType.valueOf(it) })
            "setAdTrackingEnabled" -> sdk.adTracker.isEnabled = requireNotNull(p.flag("enabled"))
            "setTrackedEvents" -> if (requireNotNull(p.flag("enabled"))) {
                setTrackedEventListener { emit("trackedEvent", it) }
            } else sdk.trackedEventListener = null
            "setDebugEvents" -> if (requireNotNull(p.flag("enabled"))) {
                setDebugEventListener { emit("debugEvent", it) }
            } else sdk.debugEventListener = null
            "presentPaywallPreview" -> return r.finish(com.revenuecat.purchases.hybridcommon.ui.presentPaywall(
                android.content.Intent(android.content.Intent.ACTION_VIEW, android.net.Uri.parse(p.text("url"))), r.activity))
            "trackCustomPaywallImpression" -> trackCustomPaywallImpression(p)
            "showPaywallView", "showCustomerCenterView", "setViewFrame", "dismissView", "resolvePaywallRequest",
            "resolvePaywallApproval" ->
                return RCEmbedded.execute(r)
            "presentPaywall", "presentPaywallIfNeeded", "presentCustomerCenter", "presentCheckpoint",
            "completeCheckpointPaywall", "resolveCheckpointError", "detachCheckpoint" -> return RCViews.execute(r)
            "isWebPurchaseRedemptionURL" -> return r.finish(isWebPurchaseRedemptionURL(p.text("url")))
            "redeemWebPurchase" -> return redeemWebPurchase(p.text("url"), r)
            "getVirtualCurrencies" -> return getVirtualCurrencies(r)
            "getCachedVirtualCurrencies" -> return r.finish(getCachedVirtualCurrencies())
            "invalidateVirtualCurrenciesCache" -> invalidateVirtualCurrenciesCache()
            "spendVirtualCurrencies" -> return spendVirtualCurrencies(p.fields("amounts"), p.optional("reference"), r)
            "overridePreferredLocale" -> overridePreferredLocale(p.optional("locale"))
            "setPurchasesAreCompletedBy" -> setPurchasesAreCompletedBy(PurchasesAreCompletedBy.valueOf(p.text("value")).name)
            "setAllowSharingStoreAccount" -> setAllowSharingAppStoreAccount(requireNotNull(p.flag("enabled")))
            "getAmazonLWAConsentStatus" -> return getAmazonLWAConsentStatus(r.boolean)
            "syncAmazonPurchase" -> {
                if (sdk.store != Store.AMAZON) return r.fail("unsupported", "Amazon store required")
                sdk.syncAmazonPurchase(p.text("productIdentifier"), p.text("receiptID"), p.text("amazonUserID"),
                    p.optional("isoCurrencyCode"), (p["price"] as? Number)?.toDouble(),
                    requireNotNull(p["purchaseTimeMillis"] as? Number).toLong())
            }
            "setAttributes" -> setAttributes(p.fields("attributes").mapValues { (_, v) ->
                require(v == null || v is String)
                v as String?
            })
            "getAttributesForCurrentUser" -> return r.finish(getAttributesForCurrentUser())
            "collectDeviceIdentifiers" -> collectDeviceIdentifiers()
            "setEmail" -> setEmail(attribute(p))
            "setPhoneNumber" -> setPhoneNumber(attribute(p))
            "setDisplayName" -> setDisplayName(attribute(p))
            "setPushToken" -> setPushToken(attribute(p))
            "setAdjustID" -> setAdjustID(attribute(p))
            "setAppsflyerID" -> setAppsflyerID(attribute(p))
            "setFBAnonymousID" -> setFBAnonymousID(attribute(p))
            "setMparticleID" -> setMparticleID(attribute(p))
            "setCleverTapID" -> setCleverTapID(attribute(p))
            "setKochavaDeviceID" -> setKochavaDeviceID(attribute(p))
            "setMixpanelDistinctID" -> setMixpanelDistinctID(attribute(p))
            "setFirebaseAppInstanceID" -> setFirebaseAppInstanceID(attribute(p))
            "setTenjinAnalyticsInstallationID" -> setTenjinAnalyticsInstallationID(attribute(p))
            "setOnesignalID" -> setOnesignalID(attribute(p))
            "setOnesignalUserID" -> setOnesignalUserID(attribute(p))
            "setAirshipChannelID" -> setAirshipChannelID(attribute(p))
            "setPostHogUserID" -> setPostHogUserID(attribute(p))
            "setAirbridgeDeviceID" -> setAirbridgeDeviceID(attribute(p))
            "setSingularDeviceID" -> setSingularDeviceID(attribute(p))
            "setMediaSource" -> setMediaSource(attribute(p))
            "setCampaign" -> setCampaign(attribute(p))
            "setAdGroup" -> setAdGroup(attribute(p))
            "setAd" -> setAd(attribute(p))
            "setKeyword" -> setKeyword(attribute(p))
            "setCreative" -> setCreative(attribute(p))
            "setSolarEngineDistinctID" -> sdk.setSolarEngineDistinctId(attribute(p))
            "setSolarEngineAccountID" -> sdk.setSolarEngineAccountId(attribute(p))
            "setSolarEngineVisitorID" -> sdk.setSolarEngineVisitorId(attribute(p))
            "setAmplitudeUserID" -> setAttributes(mapOf("\$amplitudeUserId" to attribute(p)))
            "setAmplitudeDeviceID" -> setAttributes(mapOf("\$amplitudeDeviceId" to attribute(p)))
            "setAppsFlyerConversionData" -> setAppsFlyerConversionData(p.fields("data"))
            "setAppstackAttributionParams" -> return setAppstackAttributionParams(p.fields("data").mapValues {
                requireNotNull(it.value)
            }, r)
            "trackAdDisplayed" -> trackAdDisplayed(p.fields("data"))
            "trackAdOpened" -> trackAdOpened(p.fields("data"))
            "trackAdRevenue" -> trackAdRevenue(p.fields("data"))
            "trackAdLoaded" -> trackAdLoaded(p.fields("data"))
            "trackAdFailedToLoad" -> trackAdFailedToLoad(p.fields("data"))
            "trackAdRewardEarnedUnverified" -> trackAdRewardEarnedUnverified(p.fields("data"))
            "trackRewardedAdPromptShown" -> trackRewardedAdPromptShown(p.fields("data"))
            "trackRewardedAdPromptAccepted" -> trackRewardedAdPromptAccepted(p.fields("data"))
            "getAdRewards" -> return getAdRewards(p.text("adUnitId"), r.nullable)
            "generateRewardVerificationToken" -> return r.finish(generateRewardVerificationToken(p.text("impressionId")))
            "pollRewardVerification" -> return pollRewardVerification(p.text("clientTransactionId"), r,
                p["trackingMetadata"] as? Params)
            else -> return r.fail("unsupported", "Operation unavailable on Android")
        }
        r.finish()
    }

    private fun attribute(p: Params): String? =
        if (p.flag("clear") == true) null else p.text("value")

    private fun productType(p: Params): String = p.text("type").also { require(it == "INAPP" || it == "SUBS") }

    private fun buy(r: RCRequest) {
        val p = r.args
        if (p["quantity"] != null || p["introductoryOfferEligibilityJWS"] != null ||
            p["seats"] != null || p["suppressStoreMultiSeatInvitationSheet"] != null)
            return r.fail("unsupported", "StoreKit purchase options are unavailable on Android")
        if (p["signedDiscountTimestamp"] != null || p["signedDiscountHandle"] != null || p["winBackOfferID"] != null)
            return r.fail("unsupported", "Apple offers are unavailable on Android")
        when (r.method) {
            "purchasePackage" -> {
                p.text("packageIdentifier")
                p.fields("presentedOfferingContext").text("offeringIdentifier")
                require(p["productIdentifier"] == null && p["optionIdentifier"] == null)
            }
            "purchaseProduct" -> {
                p.text("productIdentifier")
                productType(p)
                require(p["packageIdentifier"] == null && p["optionIdentifier"] == null)
            }
            "purchaseSubscriptionOption" -> {
                p.text("productIdentifier")
                p.text("optionIdentifier")
                require(p["packageIdentifier"] == null)
            }
        }
        if (r.method == "purchasePackage" || p["addOnPackages"] != null || p["addOnStoreProducts"] != null ||
            p["addOnSubscriptionOptions"] != null) {
            return RCStore(r).start()
        }
        val options = p.toMutableMap()
        if (p["googleReplacementMode"] != null)
            options["googleReplacementMode"] = requireNotNull(p["googleReplacementMode"] as? Number).toInt()
        purchase(r.activity, options, r)
    }
}
