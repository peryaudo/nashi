// SPDX-License-Identifier: Apache-2.0
// Nashi: the C enumerations that DateFormatter and Formatter name, and the range that
// DateFormatter.getObjectValue(_:for:range:) takes, as the C types iOS declares them, so that
// FoundationEssentials, which compiles DateFormatter (Sources/Foundation/ValueTypes/Essentials),
// and Nashi's module Foundation name the same imported types (__C.NSFormattingContext,
// __C._NSRange and the others). Foundation's header NSRange.h includes this one.
//
// Formatter.Context, from https://developer.apple.com/documentation/foundation/formatter/context,
// DateFormatter.Style and DateFormatter.Behavior, from
// https://developer.apple.com/documentation/foundation/dateformatter/style and
// https://developer.apple.com/documentation/foundation/dateformatter/behavior: enumerations of
// Int and UInt that equal the Objective-C constants; the integer types are the ObjectiveC module's
// (Sources/ObjCRuntime/include/objc/NSObjCRuntime.h). Swift imports each as an enumeration that
// keeps a raw value that is no case's, which is what the oracle recorded of `init(rawValue:)`
// (`Context_init_rawValue_range`, `Style_init_rawValue_large`, `Behavior_init_rawValue_large`);
// the raw values are those the oracle recorded (`Context_raw_values`, `Style_raw_values`,
// `Behavior_raw_values`; docs/spec/Foundation/DateFormatter.md). The classes are written in
// Swift, and a C header cannot place a type inside a Swift class: the enumerations have private
// Swift spellings, which DateFormatter.swift and FormatterContext.swift name.
//
// NSRange, from https://developer.apple.com/documentation/foundation/nsrange-c.struct: Swift sees
// the structure under its tag and NSRange as the alias of it.

#ifndef _NASHI_FORMATTER_TYPES_H_
#define _NASHI_FORMATTER_TYPES_H_

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSFormattingContext : NSInteger NSFormattingContext;
enum NSFormattingContext : NSInteger {
    NSFormattingContextUnknown __attribute__((swift_name("unknown"))) = 0,
    NSFormattingContextDynamic __attribute__((swift_name("dynamic"))) = 1,
    NSFormattingContextStandalone __attribute__((swift_name("standalone"))) = 2,
    NSFormattingContextListItem __attribute__((swift_name("listItem"))) = 3,
    NSFormattingContextBeginningOfSentence __attribute__((swift_name("beginningOfSentence"))) = 4,
    NSFormattingContextMiddleOfSentence __attribute__((swift_name("middleOfSentence"))) = 5,
};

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

// The open enum also represents unnamed raw values (Foundation/Locale memo).
typedef enum __attribute__((enum_extensibility(open), swift_private)) NSLocaleLanguageDirection : NSUInteger NSLocaleLanguageDirection;
enum NSLocaleLanguageDirection : NSUInteger {
    NSLocaleLanguageDirectionUnknown __attribute__((swift_name("unknown"))) = 0,
    NSLocaleLanguageDirectionLeftToRight __attribute__((swift_name("leftToRight"))) = 1,
    NSLocaleLanguageDirectionRightToLeft __attribute__((swift_name("rightToLeft"))) = 2,
    NSLocaleLanguageDirectionTopToBottom __attribute__((swift_name("topToBottom"))) = 3,
    NSLocaleLanguageDirectionBottomToTop __attribute__((swift_name("bottomToTop"))) = 4,
};

typedef struct _NSRange {
    NSUInteger location;
    NSUInteger length;
} NSRange;

#endif
