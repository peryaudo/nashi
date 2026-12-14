// SPDX-License-Identifier: Apache-2.0
#ifndef _NASHI_COMPARISON_RESULT_H_
#define _NASHI_COMPARISON_RESULT_H_

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open), swift_name("NSComparisonResult"))) NSComparisonResult : NSInteger NSComparisonResult;
enum NSComparisonResult : NSInteger {
    NSOrderedAscending __attribute__((swift_name("orderedAscending"))) = -1,
    NSOrderedSame __attribute__((swift_name("orderedSame"))) = 0,
    NSOrderedDescending __attribute__((swift_name("orderedDescending"))) = 1,
};

#endif
