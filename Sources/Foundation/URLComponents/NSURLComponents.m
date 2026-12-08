// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurlcomponents: allocating the head itself
// gives an object of `_NSSwiftURLComponents`, the class the oracle answers for `NSURLComponents()`
// (docs/spec/Foundation/URLComponents.md, A28); a program's own subclass keeps its class. The
// head's copy, which only an object of such a subclass reaches, is a null reference, as the
// oracle records it (A33); `_NSSwiftURLComponents` copies its value.

#import <Foundation/NSURLComponents.h>
#include <objc/runtime.h>

@implementation NSURLComponents

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSURLComponents class]) {
        return [objc_getRequiredClass("_NSSwiftURLComponents") allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

- (id)copyWithZone:(NSZone *)zone {
    return nil;
}

@end
