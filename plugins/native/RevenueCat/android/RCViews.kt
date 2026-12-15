@file:OptIn(com.revenuecat.purchases.InternalRevenueCatAPI::class)

package dev.jasper.revenuecat

import androidx.fragment.app.FragmentActivity
import android.os.Handler
import android.os.Looper
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import com.revenuecat.purchases.Purchases
import com.revenuecat.purchases.hybridcommon.mappers.createPresentedOfferingContextFromMap
import com.revenuecat.purchases.hybridcommon.ui.*
import com.revenuecat.purchases.ui.revenuecatui.customercenter.ShowCustomerCenter
import com.revenuecat.purchases.ui.revenuecatui.fonts.PaywallFont
import com.revenuecat.purchases.ui.revenuecatui.fonts.PaywallFontFamily

internal object RCViews {
    // A checkpoint can request an app-owned paywall or purchase. Keeping the
    // transaction lock while waiting for it would deadlock that presentation.
    private var active: RCRequest? = null
    private var activeId: String? = null
    private val presentations = mutableSetOf<String>()
    private val dialogs = mutableMapOf<String, String?>()
    // A caller can explicitly keep one app-owned presentation alive after detaching.
    private val retained = mutableSetOf<String>()
    val checkpointActive get() = active != null

    fun releaseCheckpoint(r: RCRequest) {
        if (active === r) {
            active = null
            activeId = null
            presentations.clear()
            dialogs.clear()
        }
    }

    private fun detach(id: String, requestId: String?, code: String = "detached"): Boolean {
        val previous = active ?: return false
        if (activeId != id) return false
        if (requestId != null) {
            if (!presentations.remove(requestId)) return false
            retained.add(requestId)
        }
        detachCheckpoint(id, requestId)
        // The SDK suppresses the original callback on detach.
        previous.fail(code, "Checkpoint ended without passing")
        return true
    }

    private fun checkOwner(r: RCRequest, id: String) {
        Handler(Looper.getMainLooper()).postDelayed({
            if (active === r) {
                if (r.call.isCancelled) detach(id, null) else checkOwner(r, id)
            }
        }, 1000)
    }

    fun execute(r: RCRequest) {
        val p = r.args
        when (r.method) {
            "completeCheckpointPaywall" -> {
                val requestId = p.text("requestId")
                val result = p.text("result")
                require(result in setOf("CONTINUED", "CLOSED", "NAVIGATED_BACK"))
                val current = presentations.remove(requestId)
                if (!current && !retained.remove(requestId)) return r.fail("expired", "Unknown paywall request")
                completePaywallPresentation(requestId, result)
                if (current && result == "NAVIGATED_BACK") activeId?.let { detach(it, null, "checkpoint_back") }
                return r.finish()
            }
            "resolveCheckpointError" -> {
                val requestId = p.text("requestId")
                val outcome = p["outcome"]?.let { p.fields("outcome") }
                if (!dialogs.containsKey(requestId)) return r.fail("expired", "Unknown checkpoint dialog")
                val kind = dialogs.remove(requestId)
                resolveErrorDialog(requestId, outcome)
                if (kind == "flowCouldNotBeShown") activeId?.let { detach(it, null, "checkpoint_unavailable") }
                return r.finish()
            }
            "detachCheckpoint" -> {
                return r.finish(detach(p.text("callId"), p.optional("activePaywallRequestId")))
            }
        }
        val host = r.activity as? FragmentActivity
            ?: return r.fail("unsupported", "RevenueCat UI requires FragmentActivity")
        if (host.supportFragmentManager.isStateSaved || !host.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED))
            return r.fail("not_ready", "Present from a resumed game activity")

        when (r.method) {
            "presentCustomerCenter" -> customerCenter(r, host)
            "presentCheckpoint" -> checkpoint(r)
            else -> paywall(r, host)
        }
    }

    private fun paywall(r: RCRequest, host: FragmentActivity) {
        val p = r.args
        val required = if (r.method == "presentPaywallIfNeeded") p.text("requiredEntitlementIdentifier") else null
        val source = p.optional("offeringIdentifier")?.let { id ->
            val context = requireNotNull(createPresentedOfferingContextFromMap(p.fields("presentedOfferingContext")))
            require(context.offeringIdentifier == id)
            PaywallSource.OfferingIdentifierWithPresentedOfferingContext(id, context)
        } ?: PaywallSource.DefaultOffering
        val lifecycle = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_DESTROY) r.fail("interrupted", "Paywall activity destroyed")
        }
        val options = PresentPaywallOptions(
            paywallSource = source, requiredEntitlementIdentifier = required,
            fontFamily = p.optional("androidFontResource")?.let { name ->
                require(name.matches(Regex("[a-z][a-z0-9_]*")))
                val id = host.resources.getIdentifier(name, "font", host.packageName)
                require(id != 0)
                PaywallFontFamily(listOf(PaywallFont.ResourceFont(id)))
            },
            shouldDisplayDismissButton = p.flag("displayCloseButton") ?: true,
            customVariables = p["customVariables"]?.let { p.fields("customVariables") },
            paywallListener = PaywallEvents,
            paywallResultListener = object : PaywallResultListener {
                override fun onPaywallResult(paywallResult: String) {
                    host.lifecycle.removeObserver(lifecycle)
                    val result = mapOf("result" to paywallResult)
                    emit("paywallDismissed", result)
                    r.finish(result)
                }
            })
        host.lifecycle.addObserver(lifecycle)
        try {
            presentPaywallFromFragment(host, options)
        } catch (e: Exception) {
            host.lifecycle.removeObserver(lifecycle)
            throw e
        }
    }

    private fun customerCenter(r: RCRequest, host: FragmentActivity) {
        val previous = Purchases.sharedInstance.customerCenterListener
        val registry = host.activityResultRegistry
        val key = "dev.jasper.revenuecat.customerCenter." + r.call.id
        val lifecycle = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_DESTROY) {
                Purchases.sharedInstance.customerCenterListener = previous
                r.fail("interrupted", "Customer Center activity destroyed")
            }
        }
        // The game is already RESUMED. Use the registration overload without a lifecycle owner.
        lateinit var launcher: androidx.activity.result.ActivityResultLauncher<Unit>
        launcher = registry.register(key, ShowCustomerCenter()) {
            launcher.unregister()
            host.lifecycle.removeObserver(lifecycle)
            Purchases.sharedInstance.customerCenterListener = previous
            emit("customerCenterDismissed", null)
            r.finish()
        }
        Purchases.sharedInstance.customerCenterListener = CenterEvents
        host.lifecycle.addObserver(lifecycle)
        try {
            launcher.launch(Unit)
        } catch (e: Exception) {
            launcher.unregister()
            host.lifecycle.removeObserver(lifecycle)
            Purchases.sharedInstance.customerCenterListener = previous
            throw e
        }
    }

    private fun checkpoint(r: RCRequest) {
        if (active != null) return r.fail("busy", "A checkpoint is already running")
        val p = r.args
        val identifier = p.text("identifier")
        require(identifier.matches(Regex("[A-Za-z][A-Za-z0-9_-]{0,254}")))
        val id = p.optional("callId") ?: r.call.id.toString()
        active = r
        activeId = id
        checkOwner(r, id)
        presentCheckpoint(identifier, id, p["customVariables"]?.let { p.fields("customVariables") },
            p.optional("presentationMode"), p.flag("useCustomPaywallPresenter") == true,
            p.flag("hasErrorDialogFactory") == true, object : CheckpointListener {
                override fun onCheckpointPassed(result: Params) = r.finish(result)
                override fun onCheckpointError(code: String, message: String) = r.fail(code, message)
                override fun onPaywallPresentationRequested(requestId: String, params: Params) {
                    if (r.call.isCancelled || active !== r) completePaywallPresentation(requestId, "NAVIGATED_BACK")
                    else {
                        presentations.add(requestId)
                        emit("checkpointPaywallRequested", mapOf("callId" to id, "requestId" to requestId, "params" to params))
                    }
                }
                override fun onErrorDialogRequested(requestId: String, error: Params) {
                    if (r.call.isCancelled || active !== r) resolveErrorDialog(requestId, null)
                    else {
                        dialogs[requestId] = error["kind"] as? String
                        emit("checkpointErrorRequested", mapOf("callId" to id, "requestId" to requestId, "error" to error))
                    }
                }
            })
    }

    internal object PaywallEvents : PaywallListenerWrapper() {
        override fun onPurchasePackageInitiated(rcPackage: Params, requestId: String) =
            RCEmbedded.authorize(rcPackage, requestId)
        override fun onPurchaseStarted(rcPackage: Params) = emit("paywallPurchaseStarted", rcPackage)
        override fun onPurchaseCompleted(customerInfo: Params, storeTransaction: Params) =
            emit("paywallPurchaseCompleted", mapOf("customerInfo" to customerInfo, "transaction" to transaction(storeTransaction)))
        override fun onPurchaseError(error: Params) = emit("paywallPurchaseError", error)
        override fun onPurchaseCancelled() = emit("paywallPurchaseCancelled", null)
        override fun onRestoreStarted() = emit("paywallRestoreStarted", null)
        override fun onRestoreCompleted(customerInfo: Params) = emit("paywallRestoreCompleted", customerInfo)
        override fun onRestoreError(error: Params) = emit("paywallRestoreError", error)
        override fun onInteraction(event: Map<String, Any>) = emit("paywallInteraction", event)
        override fun onWebCheckoutOpened() = emit("paywallWebCheckoutOpened", null)
        override fun onUrlOpened(url: String) = emit("paywallURLOpened", mapOf("url" to url))
    }

    internal object CenterEvents : CustomerCenterListenerWrapper() {
        override fun onFeedbackSurveyCompletedWrapper(feedbackSurveyOptionId: String) =
            emit("customerCenterFeedback", mapOf("optionId" to feedbackSurveyOptionId))
        override fun onRestoreStartedWrapper() = emit("customerCenterRestoreStarted", null)
        override fun onRestoreCompletedWrapper(customerInfo: Params) = emit("customerCenterRestoreCompleted", customerInfo)
        override fun onRestoreFailedWrapper(error: Params) = emit("customerCenterRestoreError", error)
        override fun onShowingManageSubscriptionsWrapper() = emit("customerCenterManageSubscriptions", null)
        override fun onManagementOptionSelectedWrapper(action: String, url: String?) =
            emit("customerCenterManagementOption", mapOf("action" to action, "url" to url))
        @Deprecated("Handled by onCustomActionSelectedWrapper")
        override fun onManagementOptionSelectedWrapper(action: String, customAction: String?, purchaseIdentifier: String?) = Unit
        override fun onCustomActionSelectedWrapper(actionId: String, purchaseIdentifier: String?) =
            emit("customerCenterCustomAction", mapOf("actionId" to actionId, "purchaseIdentifier" to purchaseIdentifier))
        override fun onPromotionalOfferSucceededWrapper(customerInfo: Params, transaction: Params, offerId: String) =
            emit("customerCenterPromotionalOffer", mapOf("customerInfo" to customerInfo,
                "transaction" to transaction(transaction), "offerId" to offerId))
    }
}
