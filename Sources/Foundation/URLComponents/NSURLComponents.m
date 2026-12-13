// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurlcomponents: allocating the head itself
// gives an object of `_NSSwiftURLComponents`, the class the oracle answers for `NSURLComponents()`
// (docs/spec/Foundation/URLComponents.md, A28); a program's own subclass keeps its class. The
// head returns nil for a subclass copy, consistent with the zero payload and type checks
// in A33. `_NSSwiftURLComponents` copies its value.

#import <Foundation/NSURLComponents.h>
#import <Foundation/NSString.h>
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

// NSObject's Swift description sends this message (ObjectiveC.swift).
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface _NSSwiftURLComponents : NSURLComponents
@end

extern NSString *_NashiURLComponentsDescription(_NSSwiftURLComponents *object);

@implementation _NSSwiftURLComponents (NashiDescription)

- (NSString *)description {
    return _NashiURLComponentsDescription(self);
}

@end

@interface NSURLQueryItem : NSObject
@end

@interface _NSSwiftURLQueryItem : NSURLQueryItem
@end

extern NSString *_NashiURLQueryItemDescription(NSURLQueryItem *object);

@implementation _NSSwiftURLQueryItem (NashiDescription)

- (NSString *)description {
    return _NashiURLQueryItemDescription(self);
}

@end
