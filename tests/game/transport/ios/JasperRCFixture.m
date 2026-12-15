#import "JasperNative.h"
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdatomic.h>
#if JASPER_RC_STOREKIT
#import "../../../ios/StoreKitHost.h"
#endif

static atomic_bool attributed;
static NSDictionary *responses;

// Test target only. The installer does not include this class.
@interface OfflineProtocol : NSURLProtocol
@end
@implementation OfflineProtocol
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return YES; }
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request { return request; }
- (void)startLoading {
    NSString *path = self.request.URL.lastPathComponent;
#if JASPER_RC_STOREKIT
    NSDictionary *receipt = nil;
#endif
    if ([path isEqual:@"receipts"]) {
        NSData *bytes = self.request.HTTPBody;
        if (!bytes && self.request.HTTPBodyStream) {
            NSInputStream *stream = self.request.HTTPBodyStream;
            NSMutableData *data = [NSMutableData data];
            uint8_t buffer[4096];
            [stream open];
            NSInteger n;
            while ((n = [stream read:buffer maxLength:sizeof(buffer)]) > 0) [data appendBytes:buffer length:n];
            [stream close];
            bytes = data;
        }
        NSDictionary *request = bytes ? [NSJSONSerialization JSONObjectWithData:bytes options:0 error:nil] : nil;
#if JASPER_RC_STOREKIT
        receipt = request;
#endif
        NSDictionary *rule = request[@"applied_targeting_rule"];
        if ([request[@"presented_offering_identifier"] isEqual:@"store"] &&
            [request[@"presented_placement_identifier"] isEqual:@"reward-shop"] &&
            [rule isKindOfClass:NSDictionary.class] && [rule[@"revision"] isEqual:@42] &&
            [rule[@"rule_id"] isEqual:@"fixture-rule"]) attributed = true;
    }
    NSString *file = [self.request.URL.path containsString:@"/reward_verifications/"] ? @"reward" :
        [path isEqual:@"products"] ? @"products" : [path isEqual:@"offerings"] ? @"offerings" :
        [path isEqual:@"virtual_currencies"] ? @"currencies" : @"customer";
    NSData *responseData = responses[file];
#if JASPER_RC_STOREKIT
    if ([file isEqual:@"customer"]) responseData = JasperLocalCustomer(receipt);
#endif
    if ([path isEqual:@"health_report"]) {
        BOOL invalid = [self.request.URL.path containsString:@"/offline-invalid-app/"];
        responseData = responses[invalid ? @"unhealthy" : @"health"];
    }
    BOOL config = [self.request.URL.path hasSuffix:@"/config/app"] && responses[@"config"];
    if (config) responseData = responses[@"config"];
    if ([file isEqual:@"products"]) {
        NSURLComponents *url = [NSURLComponents componentsWithURL:self.request.URL resolvingAgainstBaseURL:NO];
        NSMutableSet *ids = [NSMutableSet set];
        for (NSURLQueryItem *item in url.queryItems)
            if ([item.name isEqual:@"id"] && item.value) [ids addObject:item.value];
        NSDictionary *catalog = [NSJSONSerialization JSONObjectWithData:responseData options:0 error:nil];
        NSMutableArray *filtered = [NSMutableArray array];
        for (NSDictionary *product in catalog[@"product_details"])
            if ([ids containsObject:product[@"identifier"]]) [filtered addObject:product];
        responseData = [NSJSONSerialization dataWithJSONObject:@{@"product_details":filtered} options:0 error:nil];
    }
    NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:self.request.URL statusCode:200
        HTTPVersion:@"HTTP/1.1" headerFields:@{@"Content-Type":config ? @"application/x-rc-format" : @"application/json"}];
    [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    [self.client URLProtocol:self didLoadData:responseData];
    [self.client URLProtocolDidFinishLoading:self];
}
- (void)stopLoading {}
@end

@interface JasperRCFixture : NSObject<JasperNativePlugin>
@end

@implementation JasperRCFixture
+ (NSNumber *)attributed { return @(atomic_load(&attributed)); }
+ (NSNumber *)passed {
    if (!responses || !attributed) return @NO;
    dispatch_async(dispatch_get_main_queue(), ^{
        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(20, 75, 280, 42)];
        label.accessibilityIdentifier = @"offlineFinished";
        label.text = @"OFFLINE PASS";
        label.backgroundColor = UIColor.whiteColor;
        label.textColor = UIColor.blackColor;
        [JasperNative.window addSubview:label];
    });
    return @YES;
}
+ (NSNumber *)install:(NSArray *)args {
#if TARGET_OS_SIMULATOR
    NSString *bundle = NSBundle.mainBundle.bundleIdentifier;
    if (![bundle isEqual:@"dev.jasper.rcsmoke"] && ![bundle isEqual:@"dev.jasper.rcgame"]) return @NO;
    if (!responses) {
        NSDictionary *strings = args.firstObject;
        NSMutableDictionary *files = [NSMutableDictionary dictionary];
        for (NSString *key in @[@"customer", @"offerings", @"products", @"currencies", @"reward", @"health", @"unhealthy"]) {
            NSString *text = strings[key];
            if (![text isKindOfClass:NSString.class]) return @NO;
            files[key] = [text dataUsingEncoding:NSUTF8StringEncoding];
        }
        if (strings[@"config"]) {
            files[@"config"] = [[NSData alloc] initWithBase64EncodedString:strings[@"config"] options:0];
            if (!files[@"config"]) return @NO;
        }
        responses = files;
        [NSURLProtocol registerClass:OfflineProtocol.class];
        Method protocols = class_getInstanceMethod(NSURLSessionConfiguration.class, @selector(protocolClasses));
        method_setImplementation(protocols, imp_implementationWithBlock(^NSArray *(id self) {
            return @[OfflineProtocol.class];
        }));
    }
    return @YES;
#else
    return @NO;
#endif
}
@end
