import UIKit
import RevenueCat
import RevenueCatUI
import PurchasesHybridCommonUI

// Call the real proxy delegate using the current embedded controller and a
// Test Store package. This continuation checks the decision without buying.
@objc(Approval) final class Approval: NSObject {
    @objc static func checkTransactions() -> Bool {
        let tx = jasperRCTransaction(["transactionIdentifier": "123", "productIdentifier": "gold"])
        return JasperRCRequest.bridgeErrorCode(1, userCancelled: false) == "user_cancelled" &&
            JasperRCRequest.bridgeErrorCode(20, userCancelled: false) == "payment_pending" &&
            JasperRCRequest.bridgeErrorCode(99, userCancelled: true) == "user_cancelled" &&
            JasperRCRequest.bridgeErrorCode(99, userCancelled: false) == "rc_99" &&
            tx["deduplicationKey"] as? String == "ios:transaction:123" &&
            jasperRCTransaction([:])["deduplicationKey"] == nil
    }

    @objc static func request(_ parent: UIViewController, denied: @escaping (Bool) -> Void) {
        guard let controller = parent.children.compactMap({ $0 as? PaywallViewController }).first,
              let package = Purchases.shared.cachedOfferings?.current?.availablePackages.first
        else { return denied(false) }
        let proxy = PaywallProxy()
        proxy.delegate = JasperRCViews.events
        proxy.paywallViewController(controller, didInitiatePurchaseWith: package, resume: { allowed in
            denied(!allowed)
        })
    }
}
