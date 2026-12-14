// SPDX-License-Identifier: Apache-2.0
// Nashi: the storage of Decimal as the C structure NSDecimal, which Decimal names in Apple's
// framework build. The fields and their widths are those of FoundationEssentials/Decimal/Decimal.swift
// (an 8-bit exponent, a 4-bit length, the sign and compact flags, 18 reserved bits, and eight
// 16-bit words of mantissa); Swift imports them as the members that file declares.

#ifndef _CShims_decimal_shims_h
#define _CShims_decimal_shims_h

typedef struct {
    signed int _exponent:8;
    unsigned int _length:4;
    unsigned int _isNegative:1;
    unsigned int _isCompact:1;
    unsigned int _reserved:18;
    unsigned short _mantissa[8];
} NSDecimal;

// Open enums preserve unnamed raw values and support Swift's @unknown switch cases.
typedef enum __attribute__((enum_extensibility(open))) NSRoundingMode : unsigned long {
    NSRoundPlain __attribute__((swift_name("plain"))) = 0,
    NSRoundDown __attribute__((swift_name("down"))) = 1,
    NSRoundUp __attribute__((swift_name("up"))) = 2,
    NSRoundBankers __attribute__((swift_name("bankers"))) = 3,
} NSRoundingMode;

typedef enum __attribute__((enum_extensibility(open))) NSCalculationError : unsigned long {
    NSCalculationNoError __attribute__((swift_name("noError"))) = 0,
    NSCalculationLossOfPrecision __attribute__((swift_name("lossOfPrecision"))) = 1,
    NSCalculationUnderflow __attribute__((swift_name("underflow"))) = 2,
    NSCalculationOverflow __attribute__((swift_name("overflow"))) = 3,
    NSCalculationDivideByZero __attribute__((swift_name("divideByZero"))) = 4,
} NSCalculationError;

#endif
