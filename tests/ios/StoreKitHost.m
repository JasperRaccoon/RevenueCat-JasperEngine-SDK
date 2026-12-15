#import "JasperNativeInternal.h"
#import "StoreKitHost.h"

@protocol LocalTransport <NSObject>
+ (NSNumber *)install:(NSArray *)args;
+ (NSNumber *)attributed;
@end

@protocol LocalPlugin <NSObject>
+ (void)dispatch:(NSArray *)args call:(JasperNativeCall *)call;
@end

@interface JasperLocalStoreKit : NSObject <OfflineHost>
@end

static Class<LocalTransport> transport;
static OfflineCompletion pending;
static NSUInteger sequence;
static NSString *eventKey;
static NSMutableDictionary<NSString *, NSString *> *records;
static NSDictionary *customer;

// Exercise RevenueCat's finishing rules. Only keep synthetic product and
// transaction IDs in process. Never retain or print a JWS or an Apple receipt.
NSData *JasperLocalCustomer(NSDictionary *purchase) {
    @synchronized (records) {
        id identifier = purchase[@"transaction_id"];
        NSString *product = purchase[@"product_id"];
        if ([identifier isKindOfClass:NSNumber.class]) identifier = [identifier stringValue];
        if ([identifier isKindOfClass:NSString.class] && [identifier length] &&
            [@[@"gold", @"pass", @"unlock"] containsObject:product]) records[identifier] = product;

        NSMutableDictionary *profile = [customer mutableCopy];
        NSMutableDictionary *user = [customer[@"subscriber"] mutableCopy];
        NSMutableDictionary *history = [NSMutableDictionary dictionary];
        NSMutableDictionary *active = [NSMutableDictionary dictionary];
        NSMutableDictionary *subscriptions = [NSMutableDictionary dictionary];
        for (NSString *transaction in records) {
            NSString *sku = records[transaction];
            NSString *date = @"2025-12-01T00:00:00Z";
            if ([sku isEqual:@"pass"]) {
                NSMutableDictionary *item = [user[@"subscriptions"][sku] mutableCopy];
                item[@"store"] = @"app_store";
                item[@"store_transaction_id"] = transaction;
                subscriptions[sku] = item;
                active[@"pro"] = user[@"entitlements"][@"pro"];
            } else {
                if (!history[sku]) history[sku] = [NSMutableArray array];
                [history[sku] addObject:@{@"id":[@"local-" stringByAppendingString:transaction],
                    @"store_transaction_id":transaction, @"purchase_date":date,
                    @"store":@"app_store", @"is_sandbox":@YES}];
                if ([sku isEqual:@"unlock"]) active[@"permanent"] = @{@"product_identifier":sku, @"purchase_date":date};
            }
        }
        user[@"non_subscriptions"] = history;
        user[@"entitlements"] = active;
        user[@"subscriptions"] = subscriptions;
        profile[@"subscriber"] = user;
        return [NSJSONSerialization dataWithJSONObject:profile options:0 error:nil];
    }
}

@implementation JasperLocalStoreKit
+ (BOOL)acknowledged:(NSString *)identifier product:(NSString *)product {
    @synchronized (records) { return [records[identifier] isEqual:product]; }
}
+ (BOOL)attributed { return [[transport attributed] boolValue]; }
+ (void)request:(NSString *)method params:(NSDictionary *)params completion:(OfflineCompletion)completion {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (pending) { completion(nil, @"overlap"); return; }
        pending = [completion copy];
        eventKey = nil;
        Class<LocalPlugin> plugin = NSClassFromString(@"JasperRevenueCat");
        NSArray *args = @[method, params];
        JasperNativeCall *call = [[JasperNativeCall alloc] initWithId:++sequence plugin:@"JasperRevenueCat"
                                                             method:@"dispatch" args:args];
        [plugin dispatch:args call:call];
    });
}
@end

void jasperNativeBridgeComplete(uint64_t callId, id value, NSString *code, NSString *message) {
    OfflineCompletion complete = pending;
    pending = nil;
    if (!complete) return;
    if (callId != sequence) code = @"wrong_call";
    if (code && eventKey) code = @"unexpected_purchase_event";
    if ([value isKindOfClass:NSDictionary.class] && value[@"transaction"] &&
        ![eventKey isEqual:value[@"transaction"][@"deduplicationKey"]]) code = @"event_mismatch";
    complete(value, code);
}
void jasperNativeBridgeEmit(NSString *name, NSString *event, id payload) {
    if ([event isEqual:@"purchaseCompleted"] && [payload[@"callId"] unsignedLongLongValue] == sequence)
        eventKey = payload[@"transaction"][@"deduplicationKey"];
}
void jasperNativeBridgePause(BOOL pause) {}
void jasperNativeBridgePost(dispatch_block_t block) { block(); }
void jasperNativeBridgeForget(uint64_t callId) {}

@interface StoreKitApp : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end
@implementation StoreKitApp
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[UIViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        transport = NSClassFromString(@"JasperRCFixture");
        NSMutableDictionary *strings = [NSMutableDictionary dictionary];
        for (NSString *key in @[@"customer", @"offerings", @"products", @"currencies", @"reward", @"health", @"unhealthy"]) {
            NSURL *url = [NSBundle.mainBundle URLForResource:key withExtension:@"json"];
            strings[key] = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:nil];
        }
        NSURL *config = [NSBundle.mainBundle URLForResource:@"remote-config" withExtension:@"txt"];
        strings[@"config"] = [NSString stringWithContentsOfURL:config encoding:NSASCIIStringEncoding error:nil];
        records = [NSMutableDictionary dictionary];
        customer = [NSJSONSerialization JSONObjectWithData:[strings[@"customer"] dataUsingEncoding:NSUTF8StringEncoding]
                                                  options:0 error:nil];
        if (![[transport install:@[strings]] boolValue]) return 1;
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(StoreKitApp.class));
    }
}
