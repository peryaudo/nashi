// SPDX-License-Identifier: Apache-2.0
// What Foundation declares beside the root class: the two copying protocols, from
// https://developer.apple.com/documentation/foundation/nscopying and
// https://developer.apple.com/documentation/foundation/nsmutablecopying.
// The root class and the root protocol themselves are those of <objc/NSObject.h>.

#ifndef _FOUNDATION_NSOBJECT_H_
#define _FOUNDATION_NSOBJECT_H_

#include <objc/NSObject.h>
#include <objc/Protocol.h>
#include <Foundation/NSZone.h>

#if defined(__OBJC__)

@protocol NSCopying
- (nonnull id)copyWithZone:(nullable NSZone *)zone;
@end

@protocol NSMutableCopying
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone;
@end

#endif

#endif
