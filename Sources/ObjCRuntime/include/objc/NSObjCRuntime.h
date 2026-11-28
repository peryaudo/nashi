// SPDX-License-Identifier: Apache-2.0
// The integer types of Objective-C, declared from
// https://developer.apple.com/documentation/objectivec/nsinteger,
// https://developer.apple.com/documentation/objectivec/nsuinteger and
// https://developer.apple.com/documentation/objectivec/objective-c-constants.

#ifndef NASHI_OBJC_NSOBJCRUNTIME_H
#define NASHI_OBJC_NSOBJCRUNTIME_H

#include <limits.h>
#include <objc/objc.h>

typedef long NSInteger;
typedef unsigned long NSUInteger;

#define NSIntegerMax LONG_MAX
#define NSINTEGER_DEFINED 1

#endif
