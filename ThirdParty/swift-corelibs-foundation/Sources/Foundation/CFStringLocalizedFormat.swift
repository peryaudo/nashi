// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from __CFStringFormatLocalizedNumber in Sources/CoreFoundation/CFString.c
// of swiftlang/swift-corelibs-foundation at tag swift-6.4.3-RELEASE.
// Changed by Nashi: the ICU setup was translated to Swift and takes parsed arguments separately.

import Glibc
import FoundationEssentials
internal import _FoundationICU

enum LocalizedFormatNumber {
    private static func succeeded(_ status: UErrorCode) -> Bool { status.rawValue <= U_ZERO_ERROR.rawValue }

    /// The text written by an ICU function that fills a buffer and says how much it needed:
    /// called again with the needed capacity where the first one was too small.
    private static func filled(_ fill: (UnsafeMutablePointer<UChar>, Int32, inout UErrorCode) -> Int32) -> [UInt16]? {
        var capacity: Int32 = 64
        while true {
            var status = U_ZERO_ERROR
            var result = [UInt16](repeating: 0, count: Int(capacity))
            let length = result.withUnsafeMutableBufferPointer { fill($0.baseAddress!, capacity, &status) }
            if status == U_BUFFER_OVERFLOW_ERROR, length > capacity {
                capacity = length
                continue
            }
            guard succeeded(status) else {
                return nil
            }
            return Array(result.prefix(Int(length)))
        }
    }

    enum NumberStyle {
        case decimal, scientific, decimalOrScientific
    }

    enum NumberValue {
        case integer(Int64)
        case unsigned(UInt64)
        case double(Double)
    }

    /// One number of a format string written as the locale writes it, with the flags, width
    /// and precision of its specifier, as __CFStringFormatLocalizedNumber sets up the number
    /// formatter of the locale; nil where ICU cannot.
    static func localizedNumber(_ value: NumberValue, style: NumberStyle, locale: Locale, flags: [UInt8], width: Int32, precision: Int32?) -> [UInt16]? {
        var status = U_ZERO_ERROR
        guard let formatter = swift_unum_open(style == .scientific ? UNUM_SCIENTIFIC : UNUM_DECIMAL, nil, 0, locale.identifier, nil, &status), succeeded(status) else {
            return nil
        }
        defer { swift_unum_close(formatter) }
        func pattern() -> [UInt16] {
            filled { buffer, capacity, status in swift_unum_toPattern(formatter, 0, buffer, capacity, &status) } ?? []
        }
        func apply(_ text: [UInt16]) {
            var status = U_ZERO_ERROR
            swift_unum_applyPattern(formatter, 0, text, Int32(text.count), nil, &status)
        }
        let isInteger: Bool
        let negative: Bool
        switch value {
        case .integer(let number):
            isInteger = true
            negative = number < 0
        case .unsigned:
            isInteger = true
            negative = false
        case .double(let number):
            isInteger = false
            negative = number < 0
        }
        if style == .scientific {
            apply(Array("#E+00".utf16))
            swift_unum_setAttribute(formatter, UNUM_SIGNIFICANT_DIGITS_USED, 1)
        }
        var digits = precision ?? (isInteger ? 0 : 6)
        if style == .decimalOrScientific {
            let grouping = swift_unum_getAttribute(formatter, UNUM_GROUPING_SIZE)
            let secondary = swift_unum_getAttribute(formatter, UNUM_SECONDARY_GROUPING_SIZE)
            if digits == 0 {
                digits = 1
            }
            var text = Array("@".utf16) + [UInt16](repeating: UInt16(UInt8(ascii: "#")), count: Int(digits) - 1)
            let target: Double
            if case .double(let number) = value { target = number } else { target = 0 }
            let maximum = pow(10.0, Double(digits)), minimum = 0.0001
            if (target > 0 && (target > maximum || target < minimum)) || (target < 0 && (target < -maximum || target > -minimum)) {
                text += Array("E+00".utf16)
            } else if digits > grouping && grouping != 0 {
                text.insert(UInt16(UInt8(ascii: ",")), at: Int(digits - grouping))
                if secondary != 0 && digits > grouping + secondary {
                    text.insert(UInt16(UInt8(ascii: ",")), at: Int(digits - grouping - secondary))
                }
            }
            apply(text)
        }
        swift_unum_setAttribute(formatter, UNUM_FORMAT_WIDTH, 0)
        swift_unum_setAttribute(formatter, UNUM_MAX_FRACTION_DIGITS, digits)
        swift_unum_setAttribute(formatter, UNUM_MIN_FRACTION_DIGITS, isInteger ? 0 : digits)
        let current = pattern()
        let plus = UInt16(UInt8(ascii: "+"))
        if flags.contains(UInt8(ascii: "+")) && !negative {
            if current.first != plus {
                apply([plus] + current)
            }
        } else if current.first == plus {
            apply(Array(current.dropFirst()))
        }
        let left = flags.contains(UInt8(ascii: "-"))
        var padZero = !left && flags.contains(UInt8(ascii: "0"))
        let integerPrecision = isInteger && precision != nil
        let formatWidth = integerPrecision ? digits : width
        swift_unum_setAttribute(formatter, UNUM_FORMAT_WIDTH, formatWidth)
        if integerPrecision {
            padZero = true
        }
        let position = left ? UNUM_PAD_AFTER_SUFFIX : padZero ? UNUM_PAD_AFTER_PREFIX : UNUM_PAD_BEFORE_PREFIX
        if padZero && formatWidth > 0 && position != UNUM_PAD_BEFORE_PREFIX && isInteger {
            swift_unum_setAttribute(formatter, UNUM_MIN_INTEGER_DIGITS, formatWidth)
        }
        swift_unum_setAttribute(formatter, UNUM_PADDING_POSITION, Int32(integerPrecision ? UNUM_PAD_AFTER_PREFIX.rawValue : position.rawValue))
        let space: [UInt16] = [0x20], zero: [UInt16] = [0x30]
        if !padZero {
            swift_unum_setTextAttribute(formatter, UNUM_PADDING_CHARACTER, space, 1, &status)
        }
        if padZero && style == .decimalOrScientific {
            swift_unum_setTextAttribute(formatter, UNUM_PADDING_CHARACTER, zero, 1, &status)
        }
        if style == .scientific {
            guard digits < Int32.max else { return nil }
            swift_unum_setAttribute(formatter, UNUM_MIN_SIGNIFICANT_DIGITS, digits + 1)
            swift_unum_setAttribute(formatter, UNUM_MAX_SIGNIFICANT_DIGITS, digits + 1)
        }
        guard var written = filled({ buffer, capacity, status in
            switch value {
            case .integer(let number): return swift_unum_formatInt64(formatter, number, buffer, capacity, nil, &status)
            case .unsigned(let number):
                let digits = String(number)
                return swift_unum_formatDecimal(formatter, digits, Int32(digits.utf8.count), buffer, capacity, nil, &status)
            case .double(let number): return swift_unum_formatDouble(formatter, number, buffer, capacity, nil, &status)
            }
        }) else {
            return nil
        }
        if integerPrecision && written.count < Int(width) {
            let spaces = [UInt16](repeating: 0x20, count: Int(width) - written.count)
            written = position == UNUM_PAD_AFTER_SUFFIX ? written + spaces : spaces + written
        }
        return written
    }

}
