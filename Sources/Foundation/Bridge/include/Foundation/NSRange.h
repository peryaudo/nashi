// SPDX-License-Identifier: Apache-2.0
// A range of indexes, declared from
// https://developer.apple.com/documentation/foundation/nsrange-c.struct. Swift sees the
// structure under its tag and NSRange as the alias of it
// (https://developer.apple.com/documentation/foundation/nsrange-swift.typealias). The functions
// on ranges are not declared here. NSNotFound is the location of a range that found nothing
// (https://developer.apple.com/documentation/foundation/nsnotfound-4qp9h): the largest NSInteger.

#ifndef _FOUNDATION_NSRANGE_H_
#define _FOUNDATION_NSRANGE_H_

#include <objc/NSObjCRuntime.h>

typedef struct _NSRange {
    NSUInteger location;
    NSUInteger length;
} NSRange;

static const NSInteger NSNotFound = NSIntegerMax;

#endif
