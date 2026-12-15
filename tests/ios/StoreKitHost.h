#import <Foundation/Foundation.h>

#if !TARGET_OS_SIMULATOR || !DEBUG
#error Only the dedicated Debug simulator test target may load this file.
#endif

typedef void (^OfflineCompletion)(id value, NSString *code);

@protocol OfflineHost <NSObject>
+ (void)request:(NSString *)method params:(NSDictionary *)params completion:(OfflineCompletion)completion;
+ (BOOL)attributed;
+ (BOOL)acknowledged:(NSString *)identifier product:(NSString *)product;
@end

extern NSData *JasperLocalCustomer(NSDictionary *purchase);
