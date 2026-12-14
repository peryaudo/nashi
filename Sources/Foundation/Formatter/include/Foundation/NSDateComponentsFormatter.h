// SPDX-License-Identifier: Apache-2.0
// The open raw value domain is recorded in the DateComponentsFormatter memo, U1.

#ifndef _FOUNDATION_NSDATECOMPONENTSFORMATTER_H_
#define _FOUNDATION_NSDATECOMPONENTSFORMATTER_H_

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open), swift_private))
    NSDateComponentsFormatterUnitsStyle : NSInteger NSDateComponentsFormatterUnitsStyle;

enum NSDateComponentsFormatterUnitsStyle : NSInteger {
    NSDateComponentsFormatterUnitsStylePositional __attribute__((swift_name("positional"))) = 0,
    NSDateComponentsFormatterUnitsStyleAbbreviated __attribute__((swift_name("abbreviated"))) = 1,
    NSDateComponentsFormatterUnitsStyleShort __attribute__((swift_name("short"))) = 2,
    NSDateComponentsFormatterUnitsStyleFull __attribute__((swift_name("full"))) = 3,
    NSDateComponentsFormatterUnitsStyleSpellOut __attribute__((swift_name("spellOut"))) = 4,
    NSDateComponentsFormatterUnitsStyleBrief __attribute__((swift_name("brief"))) = 5,
};

#endif
