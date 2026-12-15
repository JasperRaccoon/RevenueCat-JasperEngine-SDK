import UIKit
import PurchasesHybridCommonUI
import RevenueCatUI

final class JasperRCViews: NSObject, PaywallViewControllerDelegateWrapper, CustomerCenterViewControllerDelegateWrapper {
    static let events = JasperRCViews()
    private static let paywall = PaywallProxy()
    private static let center = CustomerCenterProxy()
    // Do not hold the transaction lock while a checkpoint asks the app to present a paywall.
    private static var active: (id: String, request: JasperRCRequest)?
    private static var presentations: Set<String> = []
    private static var dialogs: [String: String] = [:]
    // Retained requests still need a result after the owning screen detaches.
    private static var retained: Set<String> = []
    static var checkpointActive: Bool { active != nil }

    static func releaseCheckpoint(_ r: JasperRCRequest) {
        guard active?.request === r else { return }
        active = nil
        presentations.removeAll()
        dialogs.removeAll()
    }

    @MainActor private static func detach(_ id: String, _ requestId: String?, code: String = "detached") -> Bool {
        guard let previous = active, previous.id == id else { return false }
        if let requestId {
            guard presentations.remove(requestId) != nil else { return false }
            retained.insert(requestId)
        }
        CheckpointProxy.detachCheckpoint(callId: id, activePaywallRequestId: requestId)
        previous.request.fail(code, "Checkpoint ended without passing")
        return true
    }

    @MainActor private static func checkOwner(_ r: JasperRCRequest, _ id: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            guard active?.request === r else { return }
            if r.call.isCancelled { _ = detach(id, nil) } else { checkOwner(r, id) }
        }
    }

    @MainActor static func execute(_ r: JasperRCRequest) throws {
        let p = r.args
        switch r.method {
        case "completeCheckpointPaywall":
            let requestId = try p.rcText("requestId")
            let result = try p.rcText("result")
            guard ["CONTINUED", "CLOSED", "NAVIGATED_BACK"].contains(result) else { throw RCArgumentError.invalid("result") }
            let current = presentations.remove(requestId) != nil
            guard current || retained.remove(requestId) != nil else { return r.fail("expired", "Unknown paywall request") }
            CheckpointProxy.completePaywallPresentation(requestId: requestId, result: result)
            if current, result == "NAVIGATED_BACK", let id = active?.id { _ = detach(id, nil, code: "checkpoint_back") }
            return r.finish()
        case "resolveCheckpointError":
            let requestId = try p.rcText("requestId")
            guard let kind = dialogs.removeValue(forKey: requestId) else { return r.fail("expired", "Unknown checkpoint dialog") }
            CheckpointProxy.resolveErrorDialog(requestId: requestId, outcome: p["outcome"] as? RCArgs)
            if kind == "flowCouldNotBeShown", let id = active?.id { _ = detach(id, nil, code: "checkpoint_unavailable") }
            return r.finish()
        case "detachCheckpoint":
            return try r.finish(detach(p.rcText("callId"), p.rcOptional("activePaywallRequestId")))
        default: break
        }

        // The hybrid UI looks up the active scene's key window. A missing presenter can
        // otherwise leave the Customer Center callback waiting indefinitely.
        guard let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive })
            as? UIWindowScene, let root = scene.keyWindow?.rootViewController, root.viewIfLoaded?.window != nil,
            !root.isBeingDismissed, root.presentedViewController == nil
        else { return r.fail("not_ready", "Present from an active game window without another modal") }

        switch r.method {
        case "presentCustomerCenter":
            center.delegate = events
            center.shouldShowCloseButton = try p.rcFlag("displayCloseButton", true)
            center.present {
                jasperRCEmit("customerCenterDismissed")
                r.finish()
            }
        case "presentCheckpoint":
            guard active == nil else { return r.fail("busy", "A checkpoint is already running") }
            let identifier = try p.rcText("identifier")
            guard identifier.range(of: #"\A[A-Za-z][A-Za-z0-9_-]{0,254}\z"#, options: .regularExpression) != nil
            else { throw RCArgumentError.invalid("identifier") }
            let id = try p.rcOptional("callId") ?? String(r.call.callId)
            active = (id, r)
            checkOwner(r, id)
            let present: (String, RCArgs) -> Void = { requestId, params in
                if r.call.isCancelled || active?.request !== r {
                    CheckpointProxy.completePaywallPresentation(requestId: requestId, result: "NAVIGATED_BACK")
                } else {
                    presentations.insert(requestId)
                    jasperRCEmit("checkpointPaywallRequested", ["callId": id, "requestId": requestId, "params": params])
                }
            }
            let dialog: (String, RCArgs) -> Void = { requestId, error in
                if r.call.isCancelled || active?.request !== r {
                    CheckpointProxy.resolveErrorDialog(requestId: requestId, outcome: nil)
                } else {
                    dialogs[requestId] = error["kind"] as? String ?? ""
                    jasperRCEmit("checkpointErrorRequested", ["callId": id, "requestId": requestId, "error": error])
                }
            }
            try CheckpointProxy.present(identifier: identifier, callId: id,
                customVariables: p["customVariables"] as? RCArgs, presentationMode: p.rcOptional("presentationMode"),
                onPassed: { r.finish($0) }, onError: r.fail,
                onPaywallPresentationRequested: p.rcFlag("useCustomPaywallPresenter", false) ? present : nil,
                onErrorDialogRequested: p.rcFlag("hasErrorDialogFactory", false) ? dialog : nil)
        default:
            var options = p
            options["displayCloseButton"] = try p.rcFlag("displayCloseButton", true)
            let completed: (String) -> Void = { result in
                let payload = ["result": result]
                jasperRCEmit("paywallDismissed", payload)
                r.finish(payload)
            }
            if r.method == "presentPaywallIfNeeded" {
                _ = try p.rcText("requiredEntitlementIdentifier")
                paywall.presentPaywallIfNeeded(options: options, purchaseLogicBridge: nil, delegate: events,
                                               paywallResultHandler: completed)
            } else {
                paywall.presentPaywall(options: options, purchaseLogicBridge: nil, delegate: events,
                                       paywallResultHandler: completed)
            }
        }
    }

    func paywallViewController(_ controller: PaywallViewController, didInitiatePurchaseWith package: RCArgs,
                               requestId: String) {
        JasperRCEmbedded.authorize(package, requestId)
    }

    func paywallViewController(_ controller: PaywallViewController, didChangeSizeTo size: CGSize) {
        jasperRCEmit("paywallSizeChanged", ["width": size.width, "height": size.height, "unit": "pt"] as RCArgs)
    }

    func paywallViewController(_ controller: PaywallViewController,
                               willPresentExitOfferController exit: PaywallViewController) {
        jasperRCEmit("paywallExitOfferPresented")
    }

    func paywallViewController(_ controller: PaywallViewController, didStartPurchaseWith package: RCArgs) {
        jasperRCEmit("paywallPurchaseStarted", package)
    }

    func paywallViewController(_ controller: PaywallViewController, didFinishPurchasingWith info: RCArgs,
                               transaction: RCArgs) {
        jasperRCEmit("paywallPurchaseCompleted", ["customerInfo": info, "transaction": jasperRCTransaction(transaction)])
    }

    func paywallViewControllerRequestedDismissal(_ controller: PaywallViewController) {
        JasperRCEmbedded.dismiss(controller)
    }

    func paywallViewControllerDidCancelPurchase(_ controller: PaywallViewController) {
        jasperRCEmit("paywallPurchaseCancelled")
    }

    func paywallViewControllerDidOpenWebCheckout(_ controller: PaywallViewController) {
        jasperRCEmit("paywallWebCheckoutOpened")
    }

    func paywallViewController(_ controller: PaywallViewController, didOpenURL url: String) {
        jasperRCEmit("paywallURLOpened", ["url": url])
    }

    func paywallViewController(_ controller: PaywallViewController, didTrackInteraction event: RCArgs) {
        jasperRCEmit("paywallInteraction", event)
    }

    func paywallViewController(_ controller: PaywallViewController, didFailPurchasingWith error: RCArgs) {
        jasperRCEmit("paywallPurchaseError", error)
    }

    func paywallViewControllerDidStartRestore(_ controller: PaywallViewController) {
        jasperRCEmit("paywallRestoreStarted")
    }

    func paywallViewController(_ controller: PaywallViewController, didFinishRestoringWith info: RCArgs) {
        jasperRCEmit("paywallRestoreCompleted", info)
    }

    func paywallViewController(_ controller: PaywallViewController, didFailRestoringWith error: RCArgs) {
        jasperRCEmit("paywallRestoreError", error)
    }

    func customerCenterViewControllerDidStartRestore(_ controller: CustomerCenterUIViewController) {
        jasperRCEmit("customerCenterRestoreStarted")
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController, didFinishRestoringWith info: RCArgs) {
        jasperRCEmit("customerCenterRestoreCompleted", info)
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController, didFailRestoringWith error: RCArgs) {
        jasperRCEmit("customerCenterRestoreError", error)
    }

    func customerCenterViewControllerDidShowManageSubscriptions(_ controller: CustomerCenterUIViewController) {
        jasperRCEmit("customerCenterManageSubscriptions")
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController,
                                      didStartRefundRequestForProductWithID id: String) {
        jasperRCEmit("customerCenterRefundStarted", ["productIdentifier": id])
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController,
                                      didCompleteRefundRequestForProductWithID id: String, withStatus status: String) {
        jasperRCEmit("customerCenterRefundCompleted", ["productIdentifier": id, "status": status])
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController,
                                      didCompleteFeedbackSurveyWithOptionID id: String) {
        jasperRCEmit("customerCenterFeedback", ["optionId": id])
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController,
                                      didSelectCustomerCenterManagementOption action: String, withURL url: String?) {
        jasperRCEmit("customerCenterManagementOption", ["action": action, "url": url as Any])
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController,
                                      didSelectCustomAction action: String, withPurchaseIdentifier purchaseID: String?) {
        jasperRCEmit("customerCenterCustomAction", ["actionId": action, "purchaseIdentifier": purchaseID as Any])
    }

    func customerCenterViewController(_ controller: CustomerCenterUIViewController,
                                      didSucceedWithPromotionalOffer offerId: String,
                                      customerInfoDictionary: RCArgs, transactionDictionary: RCArgs) {
        jasperRCEmit("customerCenterPromotionalOffer", ["customerInfo": customerInfoDictionary,
            "transaction": jasperRCTransaction(transactionDictionary), "offerId": offerId])
    }
}
