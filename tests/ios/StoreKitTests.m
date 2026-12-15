@import XCTest;
@import StoreKitTest;
#import "StoreKitHost.h"

@interface StoreKitTests : XCTestCase
@end
@implementation StoreKitTests

- (id)call:(NSString *)method params:(NSDictionary *)params expecting:(NSString *)expected {
    Class<OfflineHost> host = NSClassFromString(@"JasperLocalStoreKit");
    XCTAssertNotNil(host);
    XCTestExpectation *done = [self expectationWithDescription:method];
    __block id answer;
    __block NSString *failure;
    [host request:method params:params completion:^(id value, NSString *code) {
        answer = value;
        failure = code;
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:30 handler:nil];
    if (expected) XCTAssertTrue([failure isEqual:expected] && !answer, @"%@ expected %@, got %@", method, expected, failure);
    else XCTAssertTrue(failure == nil && answer != nil, @"%@ failed (%@)", method, failure ?: @"empty");
    return answer;
}

- (id)call:(NSString *)method params:(NSDictionary *)params {
    return [self call:method params:params expecting:nil];
}

- (NSString *)buy:(NSString *)method params:(NSDictionary *)params product:(NSString *)sku quantity:(NSUInteger)count {
    Class<OfflineHost> host = NSClassFromString(@"JasperLocalStoreKit");
    NSDictionary *response = [self call:method params:params];
    NSDictionary *transaction = response[@"transaction"];
    NSString *identifier = transaction[@"transactionIdentifier"];
    XCTAssertTrue(identifier.length > 0);
    XCTAssertTrue([transaction[@"productIdentifier"] isEqual:sku]);
    XCTAssertEqual([transaction[@"quantity"] unsignedIntegerValue], count);
    XCTAssertTrue([transaction[@"deduplicationKey"] isEqual:[@"ios:transaction:" stringByAppendingString:identifier]]);
    XCTAssertTrue([host acknowledged:identifier product:sku], @"Missing store transaction in the synthetic receipt response");
    return identifier;
}

- (void)testLocalPurchases {
    self.continueAfterFailure = NO;
    NSURL *url = [[NSBundle bundleForClass:self.class] URLForResource:@"Offline" withExtension:@"storekit"];
    XCTAssertNotNil(url);
    NSError *error;
    SKTestSession *session = [[SKTestSession alloc] initWithContentsOfURL:url error:&error];
    XCTAssertNotNil(session, @"SKTestSession unavailable (%@ %ld)", error.domain, (long)error.code);
    [session resetToDefaultState];
    [session clearTransactions];
    session.disableDialogs = YES;
    session.askToBuyEnabled = NO;
    XCTAssertTrue(session.disableDialogs);
    XCTAssertEqual(session.allTransactions.count, 0u);
    [self addTeardownBlock:^{
        [session clearTransactions];
        [session resetToDefaultState];
    }];

    [self call:@"setProxyURL" params:@{@"url":@"https://offline.invalid"}];
    [self call:@"configure" params:@{@"apiKey":@"appl_OFFLINE_SK_FIXTURE", @"storeKitVersion":@"STOREKIT_2",
        @"appUserID":@"offline-player", @"verificationMode":@"DISABLED", @"logLevel":@"ERROR",
        @"deviceIdentifierCollectionMode":@"MANUAL_ONLY", @"adTrackingEnabled":@NO,
        @"shouldShowInAppMessagesAutomatically":@NO}];
    NSArray *products = [self call:@"getProducts" params:@{@"type":@"INAPP", @"productIdentifiers":@[@"gold", @"unlock"]}];
    XCTAssertEqual(products.count, 2u);
    NSDictionary *offer = [self call:@"getCurrentOfferingForPlacement" params:@{@"placementIdentifier":@"reward-shop"}];
    NSDictionary *package = [offer[@"availablePackages"] firstObject];
    XCTAssertTrue([package[@"product"][@"identifier"] isEqual:@"gold"]);
    XCTAssertTrue([package[@"product"][@"title"] isEqual:@"Offline Gold"]);
    NSDictionary *args = @{@"packageIdentifier":package[@"identifier"], @"expectedProductIdentifier":@"gold",
                           @"presentedOfferingContext":package[@"presentedOfferingContext"]};
    NSString *first = [self buy:@"purchasePackage" params:args product:@"gold" quantity:1];
    NSString *second = [self buy:@"purchasePackage" params:args product:@"gold" quantity:1];
    XCTAssertFalse([first isEqual:second], @"Repeated consumable must have a new StoreKit ID");
    NSString *third = [self buy:@"purchaseProduct" params:@{@"productIdentifier":@"gold", @"type":@"INAPP",
                              @"quantity":@2} product:@"gold" quantity:2];
    NSSet *expected = [NSSet setWithObjects:first, second, third, nil];
    XCTAssertEqual(expected.count, 3u);
    NSMutableSet *store = [NSMutableSet set];
    for (SKTestTransaction *purchase in session.allTransactions) {
        if ([purchase.productIdentifier isEqual:@"gold"])
            [store addObject:@(purchase.identifier).stringValue];
    }
    XCTAssertTrue([store isEqualToSet:expected], @"Callback IDs must match SKTestSession");
    Class<OfflineHost> host = NSClassFromString(@"JasperLocalStoreKit");
    XCTAssertTrue([host attributed]);
    session.askToBuyEnabled = YES;
    XCTAssertTrue(session.askToBuyEnabled);
    [self call:@"purchaseProduct" params:@{@"productIdentifier":@"unlock", @"type":@"INAPP"} expecting:@"payment_pending"];
    SKTestTransaction *pending = nil;
    for (SKTestTransaction *purchase in session.allTransactions) {
        if ([purchase.productIdentifier isEqual:@"unlock"] && purchase.pendingAskToBuyConfirmation) pending = purchase;
    }
    XCTAssertNotNil(pending);
    NSDictionary *before = [self call:@"getCustomerInfo" params:@{@"fetchPolicy":@"FETCH_CURRENT"}];
    XCTAssertNil(before[@"entitlements"][@"active"][@"permanent"]);
    XCTAssertTrue([session declineAskToBuyTransactionWithIdentifier:pending.identifier error:&error]);
    session.askToBuyEnabled = NO;
    [self buy:@"purchaseProduct" params:@{@"productIdentifier":@"unlock", @"type":@"INAPP"}
      product:@"unlock" quantity:1];
    [self buy:@"purchasePackage" params:@{@"packageIdentifier":@"$rc_monthly", @"expectedProductIdentifier":@"pass",
                @"presentedOfferingContext":@{@"offeringIdentifier":@"main"}} product:@"pass" quantity:1];
    NSDictionary *after = [self call:@"restorePurchases" params:@{}];
    NSDictionary *access = after[@"entitlements"][@"active"];
    XCTAssertTrue([access[@"pro"][@"isActive"] boolValue]);
    XCTAssertTrue([access[@"permanent"][@"isActive"] boolValue]);
}
@end
