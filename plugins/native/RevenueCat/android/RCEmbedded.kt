@file:OptIn(com.revenuecat.purchases.InternalRevenueCatAPI::class)

package dev.jasper.revenuecat

import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.os.Handler
import android.os.Looper
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import com.revenuecat.purchases.hybridcommon.mappers.createPresentedOfferingContextFromMap
import com.revenuecat.purchases.hybridcommon.ui.HybridPurchaseLogicBridge
import com.revenuecat.purchases.hybridcommon.ui.PaywallListenerWrapper
import com.revenuecat.purchases.ui.revenuecatui.CustomVariableValue
import com.revenuecat.purchases.ui.revenuecatui.views.CustomerCenterView
import com.revenuecat.purchases.ui.revenuecatui.views.OriginalTemplatePaywallFooterView
import com.revenuecat.purchases.ui.revenuecatui.views.PaywallView
import kotlin.math.roundToInt

// The controller stays attached to the game activity, so Lua can respond to custom
// purchase logic while the paywall is visible. No Compose compiler plugin is needed.
internal object RCEmbedded {
    private var current: Overlay? = null
    val isVisible get() = current != null

    private class Overlay(val host: FragmentActivity, val kind: String, var frame: Params) : FrameLayout(host) {
        var logic: HybridPurchaseLogicBridge? = null
        var approvalTimeout: Long? = null
        val approvals = mutableSetOf<String>()
        val customRequests = mutableSetOf<String>()
        fun customRequest(event: String, data: Params) {
            customRequests += data.text("requestId")
            emit(event, data)
        }
        val lifecycle = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_DESTROY && current === this) dismiss()
        }
        override fun onLayout(changed: Boolean, left: Int, top: Int, right: Int, bottom: Int) {
            if (childCount == 0) return
            val x = ((frame["x"] as? Number)?.toDouble() ?: 0.0) * width
            val y = ((frame["y"] as? Number)?.toDouble() ?: 0.0) * height
            val w = ((frame["width"] as? Number)?.toDouble() ?: 1.0) * width
            val h = ((frame["height"] as? Number)?.toDouble() ?: 1.0) * height
            val child = getChildAt(0)
            child.measure(MeasureSpec.makeMeasureSpec(w.roundToInt(), MeasureSpec.EXACTLY),
                MeasureSpec.makeMeasureSpec(h.roundToInt(), MeasureSpec.EXACTLY))
            child.layout(x.roundToInt(), y.roundToInt(), (x + w).roundToInt(), (y + h).roundToInt())
        }
    }

    fun authorize(pkg: Params, requestId: String) {
        val view = current
        val seconds = view?.approvalTimeout
        if (view == null || seconds == null) {
            PaywallListenerWrapper.resumePurchasePackageInitiated(requestId, true)
            return
        }
        view.approvals += requestId
        emit("paywallPurchaseInitiated", mapOf("requestId" to requestId, "packageBeingPurchased" to pkg))
        Handler(Looper.getMainLooper()).postDelayed({
            if (current?.approvals?.remove(requestId) == true) {
                PaywallListenerWrapper.resumePurchasePackageInitiated(requestId, false)
                emit("paywallApprovalExpired", mapOf("requestId" to requestId))
            }
        }, seconds * 1000)
    }

    private fun dismiss() {
        val view = current ?: return
        current = null
        view.host.lifecycle.removeObserver(view.lifecycle)
        view.approvals.forEach { PaywallListenerWrapper.resumePurchasePackageInitiated(it, false) }
        view.logic?.cancelPending()
        (view.parent as? ViewGroup)?.removeView(view)
        emit("viewDismissed", mapOf("kind" to view.kind))
    }

    fun execute(r: RCRequest) {
        val p = r.args
        when (r.method) {
            "dismissView" -> {
                val visible = isVisible
                dismiss()
                return r.finish(visible)
            }
            "setViewFrame" -> {
                val view = current ?: return r.fail("not_ready", "No embedded RevenueCat view")
                view.frame = p.fields("frame")
                view.requestLayout()
                return r.finish()
            }
            "resolvePaywallRequest" -> {
                if (current?.logic == null) return r.fail("not_ready", "No custom purchase handler")
                val id = p.text("requestId")
                val result = p.text("result")
                val message = p.optional("errorMessage")
                require(result in setOf("SUCCESS", "CANCELLATION", "ERROR"))
                if (current?.customRequests?.remove(id) != true) return r.fail("expired", "Unknown paywall request")
                HybridPurchaseLogicBridge.resolveResult(id, result, message)
                return r.finish()
            }
            "resolvePaywallApproval" -> {
                val id = p.text("requestId")
                val proceed = requireNotNull(p.flag("proceed"))
                if (current?.approvals?.remove(id) != true) return r.fail("expired", "Unknown purchase approval")
                PaywallListenerWrapper.resumePurchasePackageInitiated(id, proceed)
                return r.finish()
            }
        }
        if (isVisible) return r.fail("busy", "Dismiss the current RevenueCat view first")
        val host = r.activity as? FragmentActivity ?: return r.fail("unsupported", "FragmentActivity required")
        if (!host.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED))
            return r.fail("not_ready", "Wait for the game activity to resume")
        val footer = p.flag("footer") == true
        val kind = if (r.method == "showCustomerCenterView") "customerCenter" else if (footer) "footer" else "paywall"
        val overlay = Overlay(host, kind, p["frame"]?.let { p.fields("frame") } ?: emptyMap())
        if (p.flag("interceptPurchaseInitiation") == true) {
            require(kind != "customerCenter" && p.flag("customPurchaseLogic") != true)
            val seconds = (p["approvalTimeout"] as? Number)?.toLong() ?: 30L
            require(seconds in 1L..300L)
            overlay.approvalTimeout = seconds
        }
        val context = p["presentedOfferingContext"]?.let {
            requireNotNull(createPresentedOfferingContextFromMap(p.fields("presentedOfferingContext")))
        }
        val close = { if (current === overlay) dismiss() }
        val child: View = when (kind) {
            "customerCenter" -> CustomerCenterView(context = host, customerCenterListener = RCViews.CenterEvents,
                dismissHandler = close)
            "footer" -> OriginalTemplatePaywallFooterView(context = host, listener = RCViews.PaywallEvents,
                condensed = p.flag("condensed") ?: false,
                dismissHandler = close).also {
                it.setOfferingIdAndPresentedOfferingContext(context?.offeringIdentifier, context)
            }
            else -> {
                if (p.flag("customPurchaseLogic") == true) {
                    overlay.logic = HybridPurchaseLogicBridge({ overlay.customRequest("paywallPurchaseRequested", it) },
                        { overlay.customRequest("paywallRestoreRequested", it) })
                }
                PaywallView(context = host, listener = RCViews.PaywallEvents,
                    shouldDisplayDismissButton = p.flag("displayCloseButton") ?: true,
                    purchaseLogic = overlay.logic, dismissHandler = close).also { paywall ->
                    if (context != null) paywall.setOfferingId(context.offeringIdentifier, context)
                    if (p["customVariables"] != null) paywall.setCustomVariables(
                        p.fields("customVariables").mapValues { (_, v) ->
                            when (v) {
                                is String -> CustomVariableValue.String(v)
                                is Number -> CustomVariableValue.Number(v.toDouble())
                                is Boolean -> CustomVariableValue.Boolean(v)
                                else -> throw IllegalArgumentException("Invalid paywall variable")
                            }
                        })
                }
            }
        }
        if (kind != "customerCenter") child.addOnLayoutChangeListener { _, l, t, right, bottom, oldL, oldT, oldR, oldB ->
            if (current === overlay && (right - l != oldR - oldL || bottom - t != oldB - oldT))
                emit("paywallSizeChanged", mapOf("width" to right - l, "height" to bottom - t, "unit" to "px"))
        }
        overlay.addView(child)
        host.addContentView(overlay, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT))
        current = overlay
        host.lifecycle.addObserver(overlay.lifecycle)
        r.finish(mapOf("kind" to kind))
    }
}
