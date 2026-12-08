// SPDX-License-Identifier: Apache-2.0
// The two enumerations of DateFormatter (docs/spec/Foundation/DateFormatter.md), from
// https://developer.apple.com/documentation/foundation/dateformatter/style and
// https://developer.apple.com/documentation/foundation/dateformatter/behavior, whose pages give
// them as enumerations of UInt that equal the Objective-C constants NSDateFormatter<Case>Style
// and NSDateFormatterBehavior<Case>. Swift imports each as an enumeration that keeps a raw value
// that is no case's, which is what the oracle recorded of `init(rawValue:)`
// (`Style_init_rawValue_large`, `Behavior_init_rawValue_large`). The raw values are those the
// oracle recorded (`Style_raw_values`, `Behavior_raw_values`).
//
// The class itself is written in Swift (DateFormatter.swift), and a C header cannot place a type
// inside a Swift class: the enumerations have private Swift spellings here, and
// `DateFormatter.Style` and `DateFormatter.Behavior` name them in DateFormatter.swift.

#ifndef _FOUNDATION_NSDATEFORMATTER_H_
#define _FOUNDATION_NSDATEFORMATTER_H_

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSDateFormatterStyle : NSUInteger NSDateFormatterStyle;
enum NSDateFormatterStyle : NSUInteger {
    NSDateFormatterNoStyle __attribute__((swift_name("none"))) = 0,
    NSDateFormatterShortStyle __attribute__((swift_name("short"))) = 1,
    NSDateFormatterMediumStyle __attribute__((swift_name("medium"))) = 2,
    NSDateFormatterLongStyle __attribute__((swift_name("long"))) = 3,
    NSDateFormatterFullStyle __attribute__((swift_name("full"))) = 4,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSDateFormatterBehavior : NSUInteger NSDateFormatterBehavior;
enum NSDateFormatterBehavior : NSUInteger {
    NSDateFormatterBehaviorDefault __attribute__((swift_name("default"))) = 0,
    NSDateFormatterBehavior10_4 __attribute__((swift_name("behavior10_4"))) = 1040,
};

#endif
