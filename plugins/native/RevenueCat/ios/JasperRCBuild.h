#pragma once
#import <Foundation/Foundation.h>

// The nightly sets DEBUG for the Clang target and can optimize Swift even
// in Debug. The editor imports this header into its Swift bridging header.
static inline BOOL JasperRCTestStoreAllowed(void) {
#if DEBUG
    return YES;
#else
    return NO;
#endif
}
