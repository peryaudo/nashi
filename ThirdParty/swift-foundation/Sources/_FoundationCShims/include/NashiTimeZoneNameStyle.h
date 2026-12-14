// SPDX-License-Identifier: Apache-2.0
#ifndef _NASHI_TIME_ZONE_NAME_STYLE_H_
#define _NASHI_TIME_ZONE_NAME_STYLE_H_

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSTimeZoneNameStyle : NSInteger NSTimeZoneNameStyle;
enum NSTimeZoneNameStyle : NSInteger {
    NSTimeZoneNameStyleStandard __attribute__((swift_name("standard"))) = 0,
    NSTimeZoneNameStyleShortStandard __attribute__((swift_name("shortStandard"))) = 1,
    NSTimeZoneNameStyleDaylightSaving __attribute__((swift_name("daylightSaving"))) = 2,
    NSTimeZoneNameStyleShortDaylightSaving __attribute__((swift_name("shortDaylightSaving"))) = 3,
    NSTimeZoneNameStyleGeneric __attribute__((swift_name("generic"))) = 4,
    NSTimeZoneNameStyleShortGeneric __attribute__((swift_name("shortGeneric"))) = 5,
};

#endif
