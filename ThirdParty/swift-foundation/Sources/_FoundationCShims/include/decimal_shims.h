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

#endif
