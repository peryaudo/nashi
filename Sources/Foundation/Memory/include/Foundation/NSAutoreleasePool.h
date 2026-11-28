// SPDX-License-Identifier: Apache-2.0
// The autorelease pool as an object, declared from
// https://developer.apple.com/documentation/foundation/nsautoreleasepool. The documentation
// states no Swift declaration and says the class cannot be used under automatic reference
// counting, so it is unavailable in both. +showPools is for macOS alone and is not declared.

#ifndef _FOUNDATION_NSAUTORELEASEPOOL_H_
#define _FOUNDATION_NSAUTORELEASEPOOL_H_

#include <Foundation/NSObject.h>

#if defined(__OBJC__)

OBJC_VISIBLE
OBJC_ARC_UNAVAILABLE
OBJC_SWIFT_UNAVAILABLE("use 'autoreleasepool(invoking:)' instead")
@interface NSAutoreleasePool : NSObject

+ (void)addObject:(nonnull id)anObject;
- (void)addObject:(nonnull id)anObject;
- (void)drain;

@end

#endif

#endif
