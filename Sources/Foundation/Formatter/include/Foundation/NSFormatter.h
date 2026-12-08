// SPDX-License-Identifier: Apache-2.0
// The enumeration Formatter.Context (docs/spec/Foundation/DateFormatter.md), from
// https://developer.apple.com/documentation/foundation/formatter/context, the pages of its six
// cases and of init(rawValue:), which give it as an enumeration of Int. Swift imports it as an
// enumeration that keeps a raw value that is no case's, which is what the oracle recorded of
// `init(rawValue:)` (`Context_init_rawValue_range`). The raw values are those the oracle
// recorded (`Context_raw_values`).
//
// Formatter is written in Swift (Formatter.swift), and a C header cannot place a type inside a
// Swift class: the enumeration has a private Swift spelling here, and `Formatter.Context` names
// it in FormatterContext.swift.

#ifndef _FOUNDATION_NSFORMATTER_H_
#define _FOUNDATION_NSFORMATTER_H_

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSFormattingContext : NSInteger NSFormattingContext;
enum NSFormattingContext : NSInteger {
    NSFormattingContextUnknown __attribute__((swift_name("unknown"))) = 0,
    NSFormattingContextDynamic __attribute__((swift_name("dynamic"))) = 1,
    NSFormattingContextStandalone __attribute__((swift_name("standalone"))) = 2,
    NSFormattingContextListItem __attribute__((swift_name("listItem"))) = 3,
    NSFormattingContextBeginningOfSentence __attribute__((swift_name("beginningOfSentence"))) = 4,
    NSFormattingContextMiddleOfSentence __attribute__((swift_name("middleOfSentence"))) = 5,
};

#endif
