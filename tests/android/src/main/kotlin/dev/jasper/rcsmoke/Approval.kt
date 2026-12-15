package dev.jasper.rcsmoke

import com.revenuecat.purchases.Purchases
import com.revenuecat.purchases.getOfferingsWith
import com.revenuecat.purchases.ui.revenuecatui.utils.Resumable
import dev.jasper.revenuecat.RCViews
import dev.jasper.revenuecat.bridgeErrorCode
import dev.jasper.revenuecat.transaction

// Exercise the real Hybrid Common resumable callback with a Test Store package.
// The continuation checks the decision only. It never invokes a billing API.
object Approval {
    @JvmStatic fun checkTransactions() {
        check(bridgeErrorCode(1, false) == "user_cancelled")
        check(bridgeErrorCode(20, false) == "payment_pending")
        check(bridgeErrorCode(99, true) == "user_cancelled")
        check(bridgeErrorCode(99, false) == "rc_99")
        val raw = mapOf("productIdentifier" to "gold", "purchaseToken" to "fixture-pending",
            "signature" to "fixture", "originalJson" to "{}", "transactionIdentifier" to null)
        val redacted = transaction(raw)
        check(redacted["deduplicationKey"] ==
            "android:token:b33a9f1e0fb0466f7a559c404cc1a3821f6ef14377ea3625f3daa6fe6059ec1b")
        check(redacted["transactionIdentifier"] == null)
        check(redacted.keys.none { it in setOf("purchaseToken", "signature", "originalJson") })
        check(transaction(transaction(raw, true)) == redacted)
        val order = raw - "purchaseToken" + ("transactionIdentifier" to "order")
        check(transaction(order)["deduplicationKey"] == "android:order:order")
        check(transaction(emptyMap())["deduplicationKey"] == null)
    }

    @JvmStatic fun request() {
        Purchases.sharedInstance.getOfferingsWith(
            onError = { Smoke.denied(false) },
            onSuccess = { offerings ->
                val pkg = offerings.current?.availablePackages?.firstOrNull()
                if (pkg == null) Smoke.denied(false)
                else RCViews.PaywallEvents.onPurchasePackageInitiated(pkg, Resumable { allowed ->
                    Smoke.denied(!allowed)
                })
            }
        )
    }
}
