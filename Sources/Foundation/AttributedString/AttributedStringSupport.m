// SPDX-License-Identifier: Apache-2.0
// NSObject's Swift description sends this message (as for NSIndexSet).
#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSAttributedString : NSObject
@end

extern NSString *_NashiAttributedStringDescription(NSAttributedString *string);

@implementation NSAttributedString (NashiDescription)

- (NSString *)description {
    return _NashiAttributedStringDescription(self);
}

@end
