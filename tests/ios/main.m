#import "JasperNativeInternal.h"
#include <stdatomic.h>
static atomic_bool simulatedError;
static NSString *eventKey;
static JasperNativeCall *abandoned;
static BOOL receivedAfterCancel;
static BOOL paywallCredit;
static BOOL centerDismissed;
static NSString *pendingId;
static BOOL awaitingCancellation, cancellationReceived;
static NSUInteger taps;
static NSString *customPurchase;
static NSString *customRestore;
static BOOL expired;
static NSUInteger deniedCount;

@protocol ApprovalTest <NSObject>
+ (BOOL)checkTransactions;
+ (void)request:(UIViewController *)controller denied:(void (^)(BOOL))denied;
@end

static NSData *fixture(NSString *name) {
    return [NSData dataWithContentsOfURL:[[NSBundle mainBundle] URLForResource:name withExtension:@"json"]];
}

@protocol FixtureTransport <NSObject>
+ (NSNumber *)install:(NSArray *)args;
+ (NSNumber *)attributed;
@end
static Class<FixtureTransport> transport;

@protocol RevenueCatBridge <NSObject>
+ (NSString *)platform;
+ (BOOL)isConfigured;
+ (void)dispatch:(NSArray *)args call:(JasperNativeCall *)call;
@end

static Class<RevenueCatBridge> plugin;
static UILabel *label;
static NSArray *cases;
static NSUInteger step;
static NSUInteger updates;
static NSUInteger dismissed;

static void report(NSString *status) {
    label.text = status;
    [status writeToFile:[NSTemporaryDirectory() stringByAppendingPathComponent:@"status.txt"]
        atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

static void cancelWhenPresented(JasperNativeCall *call) {
    if (call.callId != step + 1 || call.isCancelled) return;
    UIViewController *sheet = label.window.rootViewController.presentedViewController;
    if ([sheet isKindOfClass:UIAlertController.class] && [sheet.title isEqual:@"Test Store Purchase"]) {
        abandoned = call;
        [call markCancelled];
        return;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        cancelWhenPresented(call);
    });
}

static void next(void) {
    if (awaitingCancellation) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); });
        return;
    }
    if (step == cases.count) {
#if DEBUG
        if (deniedCount != 2 || !expired) { report(@"FAIL approval"); return; }
        if (taps != 2 || !cancellationReceived) { report(@"FAIL paywall approval taps"); return; }
        if (!paywallCredit || !centerDismissed) { report(@"FAIL modal events"); return; }
        if (!receivedAfterCancel) { report(@"FAIL cancelled owner event"); return; }
        report(![[transport attributed] boolValue] ? @"FAIL placement on receipt" : !simulatedError ? @"FAIL purchase error event" :
               updates && dismissed ? @"PASS" : @"FAIL events");
#else
        report(@"PASS release");
#endif
        return;
    }
    NSArray *test = cases[step];
    NSMutableDictionary *params = [test[1] mutableCopy];
    if ([params[@"interceptPurchaseInitiation"] boolValue]) pendingId = nil;
    if ([params[@"requestId"] isEqual:@"@tap"]) {
        if (!pendingId) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); });
            return;
        }
        params[@"requestId"] = pendingId;
        ++taps;
        awaitingCancellation = [params[@"proceed"] boolValue];
    }
    if ([params[@"requestId"] isEqual:@"@pending"]) params[@"requestId"] = pendingId;
    if ([params[@"requestId"] isEqual:@"@purchase"] || [params[@"requestId"] isEqual:@"@restore"]) {
        NSString *request = [params[@"requestId"] isEqual:@"@purchase"] ? customPurchase : customRestore;
        if (!request) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); });
            return;
        }
        params[@"requestId"] = request;
    }
    params[@"_bridgeVersion"] = @"1.0.0";
    NSArray *args = @[test[0], params];
    NSString *marker = test.count > 4 && [test[4] isEqual:@"Custom purchase"] ? @" custom" : @"";
    if (test.count > 4 && [test[1][@"interceptPurchaseInitiation"] boolValue]) marker = test[4];
    report([NSString stringWithFormat:@"%lu %@%@", (unsigned long)step, test[0], marker]);
    JasperNativeCall *call = [[JasperNativeCall alloc] initWithId:step+1 plugin:@"JasperRevenueCat"
                                                         method:@"dispatch" args:args];
    [plugin dispatch:args call:call];
    if (test.count > 5 && [test[5] isEqual:@"cancelOwner"]) cancelWhenPresented(call);
}

void jasperNativeBridgeComplete(uint64_t callId, id value, NSString *code, NSString *message) {
    if (callId != step + 1 || step >= cases.count) { report(@"FAIL unexpected callback"); return; }
    NSArray *test = cases[step];
    if (test.count > 5 && [test[5] isEqual:@"cancelOwner"]) { report(@"FAIL cancelled callback"); return; }
    NSString *expectedError = (test.count > 3 && test[3] != NSNull.null) ? test[3] : nil;
    if (expectedError != code && ![expectedError isEqual:code]) {
        report([NSString stringWithFormat:@"FAIL %lu code %@", (unsigned long)step, code]);
        return;
    }
    if (value && ![NSJSONSerialization isValidJSONObject:@[value]]) {
        report(@"FAIL non-JSON result");
        return;
    }
    NSDictionary *expected = test[2];
    if (!expectedError && [test[0] isEqual:@"purchasePackage"] &&
        (![eventKey hasPrefix:@"ios:transaction:"] || ![eventKey isEqual:value[@"transaction"][@"deduplicationKey"]])) {
        report(@"FAIL event id");
        return;
    }
    for (NSString *path in expected) {
        id field = value;
        for (NSString *part in [path componentsSeparatedByString:@"."]) {
            if ([part isEqual:@"@"]) { field = field ?: NSNull.null; continue; }
            if ([field isKindOfClass:NSDictionary.class]) { field = field[part]; }
            else if ([field isKindOfClass:NSArray.class] && [field count] > part.integerValue) {
                field = field[part.integerValue];
            } else { field = nil; break; }
        }
        id want = expected[path];
        BOOL matches = [want isEqual:@"!string"] ? [field isKindOfClass:NSString.class] && [field length] > 0
                                                 : [want isEqual:field];
        if (!matches) {
            report([NSString stringWithFormat:@"FAIL %lu %@", (unsigned long)step, path]);
            return;
        }
    }
    ++step;
    int delay = test.count > 4 ? 2400 : 300;
    if (!expectedError && [test[1][@"interceptPurchaseInitiation"] boolValue] && test.count <= 4) {
        Class<ApprovalTest> probe = NSClassFromString(@"Approval");
        [probe request:label.window.rootViewController denied:^(BOOL denied) {
            if (denied) ++deniedCount;
            else report(@"FAIL unexpected approval");
        }];
        delay = [test[1][@"approvalTimeout"] intValue] == 1 ? 1800 : 650;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, delay * (int64_t)NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); });
}

void jasperNativeBridgeEmit(NSString *name, NSString *event, id payload) {
    if ([event isEqual:@"purchasesError"] && [payload[@"nativeCode"] isEqual:@42]) simulatedError = true;
    if ([event isEqual:@"purchaseCompleted"]) {
        eventKey = payload[@"transaction"][@"deduplicationKey"];
        if (abandoned && [payload[@"callId"] unsignedLongLongValue] == abandoned.callId) {
            if (!abandoned.isCancelled || receivedAfterCancel || ![eventKey hasPrefix:@"ios:transaction:"] ||
                ![payload[@"transaction"][@"productIdentifier"] isEqual:@"gold"]) {
                report(@"FAIL cancelled owner event");
                return;
            }
            receivedAfterCancel = YES;
            ++step;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1800 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); });
        }
    }
    if ([event isEqual:@"customerCenterDismissed"]) centerDismissed = YES;
    if ([event isEqual:@"paywallPurchaseCompleted"]) {
        NSDictionary *tx = payload[@"transaction"];
        paywallCredit = [tx[@"productIdentifier"] isEqual:@"gold"] &&
            [tx[@"deduplicationKey"] hasPrefix:@"ios:transaction:"];
    }
    if ([event isEqual:@"paywallPurchaseInitiated"]) pendingId = payload[@"requestId"];
    if ([event isEqual:@"paywallPurchaseCancelled"] && awaitingCancellation) {
        cancellationReceived = YES;
        awaitingCancellation = NO;
    }
    if ([event isEqual:@"paywallPurchaseRequested"] && payload[@"packageBeingPurchased"])
        customPurchase = payload[@"requestId"];
    if ([event isEqual:@"paywallRestoreRequested"]) customRestore = payload[@"requestId"];
    if ([event isEqual:@"paywallApprovalExpired"]) expired = YES;
    if ([event isEqual:@"viewDismissed"]) ++dismissed;
    if ([event isEqual:@"customerInfoUpdated"] && [payload[@"entitlements"][@"active"][@"pro"][@"isActive"] boolValue])
        ++updates;
}
void jasperNativeBridgePause(BOOL pause) {}
void jasperNativeBridgePost(dispatch_block_t block) { block(); }
void jasperNativeBridgeForget(uint64_t callId) {}

@interface App : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end
@implementation App
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[UIViewController alloc] init];
    label = [[UILabel alloc] initWithFrame:self.window.bounds];
    label.accessibilityIdentifier = @"status";
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 0;
    [self.window.rootViewController.view addSubview:label];
    [self.window makeKeyAndVisible];
    plugin = NSClassFromString(@"JasperRevenueCat");
    Class<ApprovalTest> probe = NSClassFromString(@"Approval");
    if (![probe checkTransactions]) {
        report(@"FAIL transaction normalization");
        return YES;
    }
#if DEBUG
    cases = [NSJSONSerialization JSONObjectWithData:fixture(@"cases") options:0 error:nil];
    cases = [cases arrayByAddingObjectsFromArray:
        [NSJSONSerialization JSONObjectWithData:fixture(@"ios") options:0 error:nil]];
#else
    cases = [NSJSONSerialization JSONObjectWithData:fixture(@"release") options:0 error:nil];
    cases = [cases arrayByAddingObjectsFromArray:
        [NSJSONSerialization JSONObjectWithData:fixture(@"ios-release") options:0 error:nil]];
#endif
    if (!jasperNativeIsPluginClass(plugin) || ![plugin respondsToSelector:@selector(dispatch:call:)] ||
        ![[plugin platform] isEqual:@"ios"] || [plugin isConfigured] || !cases.count) {
        report(@"FAIL registry");
        return YES;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ next(); });
    return YES;
}
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        transport = NSClassFromString(@"JasperRCFixture");
        NSMutableDictionary *strings = [NSMutableDictionary dictionary];
        for (NSString *key in @[@"customer", @"offerings", @"products", @"currencies", @"reward", @"health", @"unhealthy"])
            strings[key] = [[NSString alloc] initWithData:fixture(key) encoding:NSUTF8StringEncoding];
        strings[@"config"] = [NSString stringWithContentsOfURL:[[NSBundle mainBundle] URLForResource:@"remote-config"
            withExtension:@"txt"] encoding:NSASCIIStringEncoding error:nil];
        if (![[transport install:@[strings]] boolValue]) return 1;
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(App.class));
    }
}
