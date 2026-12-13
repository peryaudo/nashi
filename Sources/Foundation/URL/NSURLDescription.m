// SPDX-License-Identifier: Apache-2.0
// NSObject's Swift description sends these messages (NSURL.md T1-T5, X5).
#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSURL : NSObject
@end

extern NSString *_NashiURLDescription(NSURL *url);

@implementation NSURL (NashiDescription)
- (NSString *)description {
    return _NashiURLDescription(self);
}

- (NSString *)debugDescription {
    return _NashiURLDescription(self);
}
@end
