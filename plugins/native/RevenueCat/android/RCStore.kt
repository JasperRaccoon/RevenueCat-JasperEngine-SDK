@file:OptIn(com.revenuecat.purchases.InternalRevenueCatAPI::class,
    com.revenuecat.purchases.ExperimentalPreviewRevenueCatPurchasesAPI::class)
@file:Suppress("DEPRECATION", "UNCHECKED_CAST")

package dev.jasper.revenuecat

import com.revenuecat.purchases.*
import com.revenuecat.purchases.Package
import com.revenuecat.purchases.hybridcommon.mappers.createPresentedOfferingContextFromMap
import com.revenuecat.purchases.hybridcommon.mappers.map
import com.revenuecat.purchases.hybridcommon.mappers.mapAsync
import com.revenuecat.purchases.models.GooglePurchasingData
import com.revenuecat.purchases.models.GoogleReplacementMode
import com.revenuecat.purchases.models.StoreProduct
import com.revenuecat.purchases.models.StoreReplacementMode
import com.revenuecat.purchases.models.SubscriptionOption

// Resolve and buy the very same native objects. A package can be reassigned to
// a different SKU between display and checkout. Also avoid dropping unmatched
// add-ons from a multi-line order when refreshing its products.
internal class RCStore(private val request: RCRequest) {
    private val sdk = Purchases.sharedInstance
    private val user = sdk.appUserID
    private val p = request.args
    private fun list(key: String) = if (p[key] == null) emptyList() else
        requireNotNull(p[key] as? List<*>).map { requireNotNull(it as? Params) }.also { require(it.isNotEmpty()) }
    private val packages = list("addOnPackages")
    private val products = list("addOnStoreProducts")
    private val options = list("addOnSubscriptionOptions")
    private val count = packages.size + products.size + options.size
    private val basePackage = request.method == "purchasePackage"
    private val baseOption = request.method == "purchaseSubscriptionOption"
    private class Unavailable : Exception()

    private fun guarded(action: () -> Unit) {
        try {
            if (request.call.isCancelled) return request.finish()
            if (sdk.appUserID != user) return request.fail("identity_changed", "Reload the store for this account")
            action()
        } catch (_: Unavailable) {
            request.fail("product_unavailable", "Reload the offering and confirm the current products")
        } catch (_: IllegalArgumentException) {
            request.fail("bad_args", "Invalid package, option or add-on")
        } catch (_: IllegalStateException) {
            request.fail("not_ready", "No active purchase context")
        } catch (_: Exception) {
            request.fail("exception", "Store selection failed")
        }
    }

    private fun failure(error: PurchasesError) = request.onError(error.map())

    fun start() = guarded {
        require(count <= 49)
        if (count > 0) {
            if (sdk.store != Store.PLAY_STORE) return@guarded request.fail("unsupported", "Add-ons require Google Play")
            require(basePackage || baseOption || p.text("type") == "SUBS")
            require(products.all { it.text("type") == "SUBS" })
        }
        if (basePackage || packages.isNotEmpty()) {
            sdk.getOfferingsWith(::failure) { offers -> guarded { select(offers) } }
        } else select(null)
    }

    private fun select(offers: Offerings?) {
        fun resolve(params: Params): Package {
            val offer = params.fields("presentedOfferingContext").text("offeringIdentifier")
            val id = params.text("packageIdentifier")
            val resolved = offers?.get(offer)?.availablePackages?.singleOrNull { it.identifier == id }
                ?: throw Unavailable()
            val expected = params.optional("expectedProductIdentifier")
            if (expected != null && resolved.product.id != expected) throw Unavailable()
            if (count > 0) require(resolved.product.purchasingData is GooglePurchasingData.Subscription)
            return resolved
        }
        val main = if (basePackage) resolve(p) else null
        val extra = packages.map(::resolve)
        val items = if (main == null) products + options + listOf(p) else products + options
        val ids = items.map { it.text("productIdentifier").substringBefore(':') }.distinct()
        if (ids.isEmpty()) checkout(main, extra, emptyList())
        else sdk.getProductsWith(ids, ProductType.SUBS, ::failure) { available ->
            guarded { checkout(main, extra, available) }
        }
    }

    private fun checkout(main: Package?, extra: List<Package>, available: List<StoreProduct>) {
        fun product(params: Params): StoreProduct {
            val id = params.text("productIdentifier")
            val plan = params.optional("googleBasePlanId")
            val full = if (plan == null) id else "$id:$plan"
            return available.singleOrNull { it.id == full && it.purchasingData is GooglePurchasingData.Subscription }
                ?: throw Unavailable()
        }
        fun option(params: Params): SubscriptionOption {
            val id = params.text("productIdentifier")
            val option = params.text("optionIdentifier")
            return available.filter { it.purchasingData.productId == id }
                .firstNotNullOfOrNull { item -> item.subscriptionOptions?.firstOrNull {
                    it.id == option && it.purchasingData is GooglePurchasingData.Subscription
                } } ?: throw Unavailable()
        }
        val activity = request.activity
        val builder = when {
            main != null -> PurchaseParams.Builder(activity, main)
            baseOption -> PurchaseParams.Builder(activity, option(p))
            else -> PurchaseParams.Builder(activity, product(p))
        }
        if (p["presentedOfferingContext"] != null) {
            val context = createPresentedOfferingContextFromMap(p.fields("presentedOfferingContext"))
            builder.presentedOfferingContext(requireNotNull(context))
        }
        p.flag("googleIsPersonalizedPrice")?.let { builder.isPersonalizedPrice(it) }
        p.optional("googleOldProductId")?.let { builder.oldProductId(it) }
        p.optional("storeReplacementMode")?.let { name ->
            val modes = listOf(StoreReplacementMode.WITHOUT_PRORATION, StoreReplacementMode.WITH_TIME_PRORATION,
                StoreReplacementMode.CHARGE_FULL_PRICE, StoreReplacementMode.CHARGE_PRORATED_PRICE, StoreReplacementMode.DEFERRED)
            builder.replacementMode(requireNotNull(modes.firstOrNull { it.name == name }))
        }
        (p["googleReplacementMode"] as? Number)?.let { mode ->
            val legacy = GoogleReplacementMode.values().firstOrNull { it.playBillingClientMode == mode.toInt() }
            builder.googleReplacementMode(requireNotNull(legacy))
        }
        if (extra.isNotEmpty()) builder.addOnPackages(extra)
        if (products.isNotEmpty()) builder.addOnStoreProducts(products.map(::product))
        if (options.isNotEmpty()) builder.addOnSubscriptionOptions(options.map(::option))
        if (request.call.isCancelled) return request.finish()
        sdk.purchaseWith(builder.build(), onError = { error, cancelled ->
            request.onError(error.map(mapOf("userCancelled" to cancelled)))
        }, onSuccess = { tx, info ->
            if (tx == null || tx.productIds.isEmpty()) request.fail("missing_transaction", "Refresh CustomerInfo")
            else info.mapAsync { customer ->
                request.onReceived(mapOf("customerInfo" to customer, "transaction" to tx.map(),
                    "productIdentifier" to tx.productIds.first()))
            }
        })
    }
}
