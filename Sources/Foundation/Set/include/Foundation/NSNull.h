// SPDX-License-Identifier: Apache-2.0
// The null object, declared from https://developer.apple.com/documentation/foundation/nsnull
// (docs/spec/Foundation/NSSet.md, D46 to D48): the one object that stands for an absent value in
// a collection that cannot hold nil. Swift makes it with the inherited `init()`; Objective-C and
// the Swift runtime, which puts it in place of an absent optional
// (stdlib/public/stubs/OptionalBridgingHelper.mm of the Swift project), ask the class for it with
// `+null`, which has no Swift page and is not imported.

#ifndef _FOUNDATION_NSNULL_H_
#define _FOUNDATION_NSNULL_H_

#include <Foundation/NSObject.h>

#if defined(__OBJC__)

OBJC_VISIBLE
@interface NSNull : NSObject <NSCopying>

+ (nonnull NSNull *)null __attribute__((availability(swift, unavailable)));

@end

#endif

#endif
