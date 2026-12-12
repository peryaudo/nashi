// SPDX-License-Identifier: Apache-2.0
// Open enums preserve unnamed raw values. See docs/spec/Foundation/NumberFormatter.md,
// the four *_raw_values and *_init_raw_value_unknown observations.
#ifndef NASHI_NSNUMBERFORMATTER_H
#define NASHI_NSNUMBERFORMATTER_H

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSNumberFormatterStyle : NSUInteger NSNumberFormatterStyle;
enum NSNumberFormatterStyle : NSUInteger {
    NSNumberFormatterNoStyle __attribute__((swift_name("none"))) = 0,
    NSNumberFormatterDecimalStyle __attribute__((swift_name("decimal"))) = 1,
    NSNumberFormatterCurrencyStyle __attribute__((swift_name("currency"))) = 2,
    NSNumberFormatterPercentStyle __attribute__((swift_name("percent"))) = 3,
    NSNumberFormatterScientificStyle __attribute__((swift_name("scientific"))) = 4,
    NSNumberFormatterSpellOutStyle __attribute__((swift_name("spellOut"))) = 5,
    NSNumberFormatterOrdinalStyle __attribute__((swift_name("ordinal"))) = 6,
    NSNumberFormatterCurrencyISOCodeStyle __attribute__((swift_name("currencyISOCode"))) = 8,
    NSNumberFormatterCurrencyPluralStyle __attribute__((swift_name("currencyPlural"))) = 9,
    NSNumberFormatterCurrencyAccountingStyle __attribute__((swift_name("currencyAccounting"))) = 10,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSNumberFormatterBehavior : NSUInteger NSNumberFormatterBehavior;
enum NSNumberFormatterBehavior : NSUInteger {
    NSNumberFormatterBehaviorDefault __attribute__((swift_name("default"))) = 0,
    NSNumberFormatterBehavior10_4 __attribute__((swift_name("behavior10_4"))) = 1040,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSNumberFormatterPadPosition : NSUInteger NSNumberFormatterPadPosition;
enum NSNumberFormatterPadPosition : NSUInteger {
    NSNumberFormatterPadBeforePrefix __attribute__((swift_name("beforePrefix"))) = 0,
    NSNumberFormatterPadAfterPrefix __attribute__((swift_name("afterPrefix"))) = 1,
    NSNumberFormatterPadBeforeSuffix __attribute__((swift_name("beforeSuffix"))) = 2,
    NSNumberFormatterPadAfterSuffix __attribute__((swift_name("afterSuffix"))) = 3,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSNumberFormatterRoundingMode : NSUInteger NSNumberFormatterRoundingMode;
enum NSNumberFormatterRoundingMode : NSUInteger {
    NSNumberFormatterRoundCeiling __attribute__((swift_name("ceiling"))) = 0,
    NSNumberFormatterRoundFloor __attribute__((swift_name("floor"))) = 1,
    NSNumberFormatterRoundDown __attribute__((swift_name("down"))) = 2,
    NSNumberFormatterRoundUp __attribute__((swift_name("up"))) = 3,
    NSNumberFormatterRoundHalfEven __attribute__((swift_name("halfEven"))) = 4,
    NSNumberFormatterRoundHalfDown __attribute__((swift_name("halfDown"))) = 5,
    NSNumberFormatterRoundHalfUp __attribute__((swift_name("halfUp"))) = 6,
};
#endif
