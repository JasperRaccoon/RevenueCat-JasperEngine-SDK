import Foundation
import UIKit
@_spi(Experimental) import RevenueCat
import PurchasesHybridCommon

// StoreKit's quantity, signed intro eligibility and confirmation scene need the
// native builder. Keep the actual signed promo object on the native side.
@MainActor
enum JasperRCStore {
    private struct Signed {
        let product: String
        let user: String
        let offer: PromotionalOffer
        let timestamp: String
    }
    private static var signatures = [String: Signed]()
    // Same compiler gate as RevenueCat's PurchaseParamsValidator.
    private static var builtWithSeatSupport: Bool {
        #if compiler(>=6.4.4)
        return true
        #else
        return false
        #endif
    }
    private static var generation = UUID()
    static func clearOffers() {
        signatures.removeAll()
        generation = UUID()
    }

    static func execute(_ r: JasperRCRequest) async {
        let sdk = Purchases.shared
        let user = sdk.appUserID
        let initialGeneration = generation
        let p = r.args
        do {
            let seatQuery = r.method == "getMultiSeatInfo" || r.method == "presentMultiSeatInvitationSheet"
            let seatOptions = p["seats"] != nil || p["suppressStoreMultiSeatInvitationSheet"] != nil
            if seatQuery || seatOptions {
                guard builtWithSeatSupport, #available(iOS 16.0, *) else {
                    return r.fail("unsupported", "Multiseat subscriptions require Xcode 27.3 and iOS 16 or newer")
                }
                if seatQuery {
                    guard #available(iOS 27.3, *) else {
                        return r.fail("unsupported", "Seat pricing and invitations require iOS 27.3")
                    }
                }
            }
            let item: StoreProduct
            let builder: PurchaseParams.Builder
            if p["packageIdentifier"] != nil || p["presentedOfferingContext"] != nil {
                let info = try p.rcObject("presentedOfferingContext")
                let offeringID = try info.rcText("offeringIdentifier")
                var targeting: PresentedOfferingContext.TargetingContext?
                if let target = info["targetingContext"] as? RCArgs {
                    guard let revision = target["revision"] as? Int else { throw RCArgumentError.invalid("revision") }
                    targeting = try .init(revision: revision, ruleId: target.rcText("ruleId"))
                }
                let context = try PresentedOfferingContext(offeringIdentifier: offeringID,
                    placementIdentifier: info.rcOptional("placementIdentifier"), targetingContext: targeting)
                let offerings = try await sdk.offerings()
                guard let offering = offerings.all[offeringID]
                else { return r.fail("product_unavailable", "Offering unavailable") }
                let pkg: Package
                if let packageID = try p.rcOptional("packageIdentifier") {
                    guard let resolved = offering.package(identifier: packageID)
                    else { return r.fail("product_unavailable", "No such package in this offering") }
                    pkg = resolved
                } else {
                    // StoreKit can only preserve a placement through a Package.
                    let id = try p.rcText("productIdentifier")
                    let matches = offering.availablePackages.filter { $0.storeProduct.productIdentifier == id }
                    guard matches.count == 1, let resolved = matches.first
                    else { return r.fail("product_unavailable", "Select a package from this offering") }
                    pkg = resolved
                }
                item = pkg.storeProduct
                if let expected = try p.rcOptional("expectedProductIdentifier"), expected != item.productIdentifier {
                    return r.fail("product_unavailable", "Reload the offering and confirm the current product")
                }
                builder = PurchaseParams.Builder(package: Package(identifier: pkg.identifier, packageType: pkg.packageType,
                    storeProduct: item, presentedOfferingContext: context, webCheckoutUrl: pkg.webCheckoutUrl))
            } else {
                let productID = try p.rcText("productIdentifier")
                guard let product = await sdk.products([productID]).first(where: { $0.productIdentifier == productID })
                else { return r.fail("product_unavailable", "Store product unavailable") }
                item = product
                builder = PurchaseParams.Builder(product: item)
            }
            guard !r.call.isCancelled else { return r.finish() }
            guard user == sdk.appUserID, generation == initialGeneration
            else { return r.fail("identity_changed", "Reload offers after changing user") }
            let productID = item.productIdentifier
            func remember(_ offer: PromotionalOffer) -> RCArgs {
                let timestamp = String(offer.signedData.timestamp)
                let handle = UUID().uuidString
                if signatures.count >= 64 { signatures.removeAll() }
                signatures[handle] = Signed(product: productID, user: user, offer: offer, timestamp: timestamp)
                var result: RCArgs = ["identifier": offer.signedData.identifier, "timestamp": offer.signedData.timestamp]
                if p["includeStoreDetails"] as? Bool == true { result = offer.rc_dictionary }
                result["signedDiscountHandle"] = handle
                return result
            }

            switch r.method {
            case "getMultiSeatInfo":
                guard #available(iOS 27.3, *) else { return r.fail("unsupported", "Requires iOS 27.3") }
                let tiers: [RCArgs] = item.multiSeatTieredPricing?.priceTiers.map { tier in
                    var fields: RCArgs = ["minimumSeats": tier.minimumSeats,
                        "pricePerSeat": NSDecimalNumber(decimal: tier.pricePerSeat).stringValue,
                        "localizedPricePerSeatString": tier.localizedPricePerSeatString]
                    fields["maximumSeats"] = tier.maximumSeats
                    fields["currencyCode"] = tier.currencyCode
                    return fields
                } ?? []
                return r.finish(["supportsMultiSeatPurchase": item.supportsMultiSeatPurchase,
                                 "priceTiers": tiers] as RCArgs)
            case "presentMultiSeatInvitationSheet":
                guard #available(iOS 27.3, *) else { return r.fail("unsupported", "Requires iOS 27.3") }
                guard let host = JasperNative.viewController, host.viewIfLoaded?.window != nil else {
                    return r.fail("not_ready", "No foreground view controller")
                }
                try await sdk.presentMultiSeatInvitationSheet(for: item, from: host)
                return r.finish()
            case "getEligiblePromotionalOffers":
                let offers = await sdk.eligiblePromotionalOffers(forProduct: item)
                guard user == sdk.appUserID, generation == initialGeneration
                else { return r.fail("identity_changed", "Reload promotional offers") }
                return r.finish(offers.map(remember))
            case "getPromotionalOffer":
                let discountID = try p.rcText("discountIdentifier")
                guard let discount = item.discounts.first(where: { $0.offerIdentifier == discountID })
                else { return r.fail("offer_unavailable", "Discount is unavailable on this product") }
                let offer = try await sdk.promotionalOffer(forProductDiscount: discount, product: item)
                guard user == sdk.appUserID, generation == initialGeneration
                else { return r.fail("identity_changed", "Reload promotional offers") }
                return r.finish(remember(offer))
            case "getEligibleWinBackOffers":
                guard #available(iOS 18.0, *) else { return r.fail("unsupported", "Win-back offers require iOS 18") }
                let offers = try await sdk.eligibleWinBackOffers(forProduct: item)
                guard user == sdk.appUserID, generation == initialGeneration
                else { return r.fail("identity_changed", "Reload win-back offers") }
                return r.finish(offers.map { $0.rc_dictionary })
            default: break
            }

            let handle = try p.rcOptional("signedDiscountHandle")
            let timestamp = try p.rcOptional("signedDiscountTimestamp")
            if handle != nil || timestamp != nil {
                let matches = signatures.filter { id, signed in
                    signed.product == productID && signed.user == user &&
                        (handle != nil ? id == handle : signed.timestamp == timestamp)
                }
                guard matches.count == 1, let (id, signed) = matches.first
                else { return r.fail("offer_unavailable", "Use a fresh offer handle for this product and user") }
                signatures.removeValue(forKey: id)
                _ = builder.with(promotionalOffer: signed.offer)
            }
            if let offerID = try p.rcOptional("winBackOfferID") {
                guard #available(iOS 18.0, *) else { return r.fail("unsupported", "Win-back offers require iOS 18") }
                let offers = try await sdk.eligibleWinBackOffers(forProduct: item)
                guard let offer = offers.first(where: { $0.discount.offerIdentifier == offerID })
                else { return r.fail("offer_unavailable", "No matching eligible win-back offer") }
                _ = builder.with(winBackOffer: offer)
            }
            if p["quantity"] != nil {
                guard let count = p["quantity"] as? Int, (1...10).contains(count),
                      count == 1 || item.productType == .consumable
                else { throw RCArgumentError.invalid("quantity") }
                _ = builder.with(quantity: count)
            }
            if seatOptions {
                guard #available(iOS 16.0, *) else { return r.fail("unsupported", "Requires iOS 16") }
                guard p["quantity"] == nil else { throw RCArgumentError.invalid("quantity") }
                if p["seats"] != nil {
                    guard let seats = p["seats"] as? Int, seats > 0 else { throw RCArgumentError.invalid("seats") }
                    _ = builder.with(seats: seats)
                }
                if p["suppressStoreMultiSeatInvitationSheet"] != nil {
                    _ = try builder.with(suppressStoreMultiSeatInvitationSheet: p.rcFlag("suppressStoreMultiSeatInvitationSheet", false))
                }
            }
            if let jws = try p.rcOptional("introductoryOfferEligibilityJWS") {
                _ = builder.with(introductoryOfferEligibilityJWS: jws)
            }
            if #available(iOS 17.0, *), let scene = JasperNative.window?.windowScene {
                _ = builder.with(confirmInScene: scene)
            }
            guard !r.call.isCancelled else { return r.finish() }
            guard user == sdk.appUserID, generation == initialGeneration
            else { return r.fail("identity_changed", "User changed before purchase") }
            let result = try await sdk.purchase(builder.build())
            guard !result.userCancelled else { return r.fail("user_cancelled", "Purchase cancelled") }
            guard let tx = result.transaction else { return r.fail("missing_transaction", "Refresh CustomerInfo") }
            var transaction = jasperRCTransaction(tx.dictionary)
            transaction["quantity"] = tx.quantity
            r.finish(["customerInfo": result.customerInfo.dictionary, "transaction": transaction,
                      "productIdentifier": tx.productIdentifier] as RCArgs)
        } catch RCArgumentError.invalid(let field) {
            r.fail("bad_args", "Invalid " + field)
        } catch {
            r.fail(ErrorContainer(error: error, extraPayload: [:]))
        }
    }
}
