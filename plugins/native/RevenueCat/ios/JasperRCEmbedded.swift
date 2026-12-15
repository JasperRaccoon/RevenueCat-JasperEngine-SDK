import UIKit
import RevenueCat
import PurchasesHybridCommonUI
import RevenueCatUI

// Only the embedded controller's rectangle consumes gestures. The remainder
// belongs to the game's view, including after a size class or orientation change.
private final class JasperRCHost: UIView {
    var region: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1) {
        didSet { setNeedsLayout() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        subviews.first?.frame = CGRect(x: bounds.width * region.minX, y: bounds.height * region.minY,
                                       width: bounds.width * region.width, height: bounds.height * region.height)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        subviews.first?.frame.contains(point) ?? false
    }
}

final class JasperRCEmbedded {
    private static var current: JasperRCEmbedded?
    static var isVisible: Bool { current != nil }
    private let kind: String
    private let proxy = PaywallProxy()
    private var logic: HybridPurchaseLogicBridge?
    private var approvalTimeout: TimeInterval?
    private var approvals: Set<String> = []
    private var customRequests: Set<String> = []
    private weak var child: UIViewController?
    private weak var host: JasperRCHost?

    private init(kind: String) { self.kind = kind }

    static func authorize(_ pkg: RCArgs, _ requestId: String) {
        guard let view = current, let timeout = view.approvalTimeout else {
            return PaywallProxy.resumePurchasePackageInitiated(requestId: requestId, shouldProceed: true)
        }
        view.approvals.insert(requestId)
        jasperRCEmit("paywallPurchaseInitiated", ["requestId": requestId, "packageBeingPurchased": pkg])
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout) {
            guard current?.approvals.remove(requestId) != nil else { return }
            PaywallProxy.resumePurchasePackageInitiated(requestId: requestId, shouldProceed: false)
            jasperRCEmit("paywallApprovalExpired", ["requestId": requestId])
        }
    }

    private func customRequest(_ event: String, _ data: RCArgs) {
        guard let id = data["requestId"] as? String else { return }
        customRequests.insert(id)
        jasperRCEmit(event, data)
    }

    private static func region(_ params: RCArgs) -> CGRect {
        CGRect(x: params["x"] as? Double ?? 0, y: params["y"] as? Double ?? 0,
               width: params["width"] as? Double ?? 1, height: params["height"] as? Double ?? 1)
    }

    static func dismiss(_ controller: UIViewController? = nil) {
        guard let view = current, controller == nil || view.child === controller else { return }
        current = nil
        for id in view.approvals {
            PaywallProxy.resumePurchasePackageInitiated(requestId: id, shouldProceed: false)
        }
        view.logic?.cancelPending()
        view.child?.willMove(toParent: nil)
        view.child?.view.removeFromSuperview()
        view.child?.removeFromParent()
        view.host?.removeFromSuperview()
        jasperRCEmit("viewDismissed", ["kind": view.kind])
    }

    static func execute(_ r: JasperRCRequest) throws {
        let p = r.args
        switch r.method {
        case "dismissView":
            let visible = isVisible
            dismiss()
            return r.finish(visible)
        case "setViewFrame":
            guard let host = current?.host else { return r.fail("not_ready", "No embedded RevenueCat view") }
            host.region = region(try p.rcObject("frame"))
            return r.finish()
        case "resolvePaywallRequest":
            guard current?.logic != nil else { return r.fail("not_ready", "No custom purchase handler") }
            let id = try p.rcText("requestId")
            let result = try p.rcText("result")
            let message = try p.rcOptional("errorMessage")
            guard ["SUCCESS", "ERROR", "CANCELLATION"].contains(result) else { throw RCArgumentError.invalid("result") }
            guard current?.customRequests.remove(id) != nil else { return r.fail("expired", "Unknown paywall request") }
            HybridPurchaseLogicBridge.resolveResult(requestId: id, resultString: result, errorMessage: message)
            return r.finish()
        case "resolvePaywallApproval":
            let id = try p.rcText("requestId")
            guard p["proceed"] != nil else { throw RCArgumentError.invalid("proceed") }
            let proceed = try p.rcFlag("proceed", false)
            guard current?.approvals.remove(id) != nil else { return r.fail("expired", "Unknown purchase approval") }
            PaywallProxy.resumePurchasePackageInitiated(requestId: id, shouldProceed: proceed)
            return r.finish()
        default: break
        }
        guard !isVisible else { return r.fail("busy", "Dismiss the current RevenueCat view first") }
        guard let parent = JasperNative.viewController, parent.viewIfLoaded?.window != nil,
              !parent.isBeingDismissed else { return r.fail("not_ready", "Game view unavailable") }
        let footer = try p.rcFlag("footer", false)
        let kind = r.method == "showCustomerCenterView" ? "customerCenter" : footer ? "footer" : "paywall"
        let view = JasperRCEmbedded(kind: kind)
        if try p.rcFlag("interceptPurchaseInitiation", false) {
            let seconds = p["approvalTimeout"] as? Int ?? 30
            guard kind != "customerCenter", p["customPurchaseLogic"] as? Bool != true, (1...300).contains(seconds)
            else { throw RCArgumentError.invalid("interceptPurchaseInitiation") }
            // DefaultPaywallView goes directly to purchase() without asking the initiation delegate.
            // Reject known missing templates up front. A runtime fallback can still bypass this hook.
            let offerings = Purchases.shared.cachedOfferings
            let id = try p.rcOptional("offeringIdentifier")
            let offer = id == nil ? offerings?.current : id.flatMap { offerings?.all[$0] }
            guard offer?.hasPaywall == true else {
                return r.fail("approval_unavailable", "Load an offering with a configured paywall before interception")
            }
            view.approvalTimeout = TimeInterval(seconds)
        }
        view.proxy.delegate = JasperRCViews.events
        let child: UIViewController
        if kind == "customerCenter" {
            let center = CustomerCenterUIViewController()
            center.delegate = JasperRCViews.events
            center.shouldShowCloseButton = try p.rcFlag("displayCloseButton", true)
            center.onCloseHandler = { [weak center] in if let center { dismiss(center) } }
            child = center
        } else if footer {
            if let id = try p.rcOptional("offeringIdentifier") {
                child = view.proxy.createFooterPaywallView(offeringIdentifier: id,
                    presentedOfferingContext: try p.rcObject("presentedOfferingContext"))
            } else { child = view.proxy.createFooterPaywallView() }
        } else {
            let params = PaywallViewCreationParams()
            params.offeringIdentifier = try p.rcOptional("offeringIdentifier")
            params.presentedOfferingContext = p["presentedOfferingContext"] as? RCArgs
            params.customVariables = p["customVariables"] as? RCArgs
            params.displayCloseButton = NSNumber(value: try p.rcFlag("displayCloseButton", true))
            if try p.rcFlag("customPurchaseLogic", false) {
                view.logic = HybridPurchaseLogicBridge(onPerformPurchase: { [weak view] data in
                    view?.customRequest("paywallPurchaseRequested", data)
                }, onPerformRestore: { [weak view] data in view?.customRequest("paywallRestoreRequested", data) })
                params.purchaseLogicBridge = view.logic
            }
            child = view.proxy.createPaywallView(params: params)
        }
        let host = JasperRCHost(frame: parent.view.bounds)
        host.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.region = region(p["frame"] as? RCArgs ?? [:])
        view.host = host
        view.child = child
        current = view
        parent.addChild(child)
        parent.view.addSubview(host)
        host.addSubview(child.view)
        child.didMove(toParent: parent)
        r.finish(["kind": kind])
    }
}
