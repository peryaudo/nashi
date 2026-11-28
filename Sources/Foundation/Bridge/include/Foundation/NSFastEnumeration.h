// SPDX-License-Identifier: Apache-2.0
// The protocol behind `for ... in` of Objective-C and the structure it keeps its place in,
// declared from https://developer.apple.com/documentation/foundation/nsfastenumeration and
// https://developer.apple.com/documentation/foundation/nsfastenumerationstate. NSArray
// conforms to it; the Swift standard library conforms the objects an Array becomes.

#ifndef _FOUNDATION_NSFASTENUMERATION_H_
#define _FOUNDATION_NSFASTENUMERATION_H_

#include <Foundation/NSObject.h>

#if defined(__OBJC__)

typedef struct {
    unsigned long state;
    id __unsafe_unretained _Nullable * _Nullable itemsPtr;
    unsigned long * _Nullable mutationsPtr;
    unsigned long extra[5];
} NSFastEnumerationState;

@protocol NSFastEnumeration

- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state
                                  objects:(id __unsafe_unretained _Nullable [_Nonnull])buffer
                                    count:(NSUInteger)len;

@end

#endif

#endif
