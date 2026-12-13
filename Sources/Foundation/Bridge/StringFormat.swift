// SPDX-License-Identifier: Apache-2.0
// The two initializers of String that fill a format string from arguments,
// https://developer.apple.com/documentation/swift/string/init(format:_:) and
// https://developer.apple.com/documentation/swift/string/init(format:arguments:), with the
// specifiers of
// https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/formatSpecifiers.html
// (docs/spec/Foundation/String.md, "Format initializers"): those of printf, which the C library
// formats one at a time (StringFormatSupport.m), `%@` for the description of an object, `%C` and `%S` for UTF-16, and
// `n$` for an argument by its position. A width on `%@` is not applied and a specifier the
// format ends in is left out, as that memo says. Locale-aware numbers follow
// __CFStringFormatLocalizedNumber in Apple's swift-corelibs-foundation CFString.c.

import ObjectiveC
import Glibc
import FoundationEssentials
internal import _FoundationICU

extension String {
    public init(format: String, _ arguments: any CVarArg...) {
        self = String.filled(format, from: arguments)
    }

    public init(format: String, arguments: [any CVarArg]) {
        self = String.filled(format, from: arguments)
    }

    // https://developer.apple.com/documentation/swift/string/init(format:locale:_:)
    public init(format: String, locale: Locale?, _ arguments: any CVarArg...) {
        self = String.filled(format, from: arguments, locale: locale)
    }

    // https://developer.apple.com/documentation/swift/string/init(format:locale:arguments:)
    public init(format: String, locale: Locale?, arguments: [any CVarArg]) {
        self = String.filled(format, from: arguments, locale: locale)
    }

    /// The printf conversions that the C library formats, each from one argument.
    private static let conversionsOfC = Set("diouxXcsfFeEgGaAp".utf8)

    /// The conversions the specifiers page lists under a second, capital name, which the C
    /// library does not format.
    private static let olderNames: [UInt8: UInt8] = [
        UInt8(ascii: "D"): UInt8(ascii: "d"), UInt8(ascii: "U"): UInt8(ascii: "u"), UInt8(ascii: "O"): UInt8(ascii: "o"),
    ]

    static func filled(_ format: String, from arguments: [any CVarArg], locale: Locale? = nil) -> String {
        let bytes = Array(format.utf8)
        var result: [UInt8] = []
        var index = 0
        var taken = 0

        func isDigit(_ at: Int) -> Bool {
            at < bytes.count && bytes[at] >= UInt8(ascii: "0") && bytes[at] <= UInt8(ascii: "9")
        }
        func nextArgument() -> any CVarArg {
            taken += 1
            return arguments[taken - 1]
        }

        while index < bytes.count {
            guard bytes[index] == UInt8(ascii: "%") else {
                result.append(bytes[index])
                index += 1
                continue
            }
            var cursor = index + 1
            // `n$`: the argument at a position, counted from 1.
            var position: Int?
            var digits = cursor
            var number = 0
            while isDigit(digits), number < 1_000_000 {
                number = number * 10 + Int(bytes[digits] - UInt8(ascii: "0"))
                digits += 1
            }
            if digits > cursor, digits < bytes.count, bytes[digits] == UInt8(ascii: "$") {
                position = number - 1
                cursor = digits + 1
            }
            // Flags, width and precision, as text; `*` takes each from the arguments.
            var layout: [UInt8] = []
            while cursor < bytes.count, "-+ #0'".utf8.contains(bytes[cursor]) {
                layout.append(bytes[cursor])
                cursor += 1
            }
            if cursor < bytes.count, bytes[cursor] == UInt8(ascii: "*") {
                let width = Int32(truncatingIfNeeded: nextArgument()._cVarArgEncoding[0])
                if width < 0 {
                    layout.append(UInt8(ascii: "-"))
                }
                layout.append(contentsOf: String(width.magnitude).utf8)
                cursor += 1
            } else {
                while isDigit(cursor) {
                    layout.append(bytes[cursor])
                    cursor += 1
                }
            }
            if cursor < bytes.count, bytes[cursor] == UInt8(ascii: ".") {
                cursor += 1
                if cursor < bytes.count, bytes[cursor] == UInt8(ascii: "*") {
                    // A precision below zero is no precision.
                    let precision = Int32(truncatingIfNeeded: nextArgument()._cVarArgEncoding[0])
                    if precision >= 0 {
                        layout.append(contentsOf: ".\(precision)".utf8)
                    }
                    cursor += 1
                } else {
                    layout.append(UInt8(ascii: "."))
                    while isDigit(cursor) {
                        layout.append(bytes[cursor])
                        cursor += 1
                    }
                }
            }
            var modifier: [UInt8] = []
            while cursor < bytes.count, "hlqLjzt".utf8.contains(bytes[cursor]) {
                modifier.append(bytes[cursor])
                cursor += 1
            }
            guard cursor < bytes.count else {
                break
            }
            // `%D`, `%U` and `%O` are `%d`, `%u` and `%o` under their older names.
            let conversion = String.olderNames[bytes[cursor]] ?? bytes[cursor]
            cursor += 1
            func argument() -> any CVarArg {
                if let position {
                    return arguments[position]
                }
                return nextArgument()
            }
            if conversion == UInt8(ascii: "%") {
                result.append(conversion)
            } else if conversion == UInt8(ascii: "@") {
                result.append(contentsOf: description(ofObjectAt: argument()._cVarArgEncoding[0], locale: locale).utf8)
            } else if conversion == UInt8(ascii: "C") {
                let unit = UInt16(truncatingIfNeeded: argument()._cVarArgEncoding[0])
                result.append(contentsOf: String(decoding: [unit], as: UTF16.self).utf8)
            } else if conversion == UInt8(ascii: "S") {
                if let units = UnsafePointer<UInt16>(bitPattern: argument()._cVarArgEncoding[0]) {
                    var count = 0
                    while units[count] != 0 { count += 1 }
                    result.append(contentsOf: String(decoding: UnsafeBufferPointer(start: units, count: count), as: UTF16.self).utf8)
                } else {
                    result.append(contentsOf: "(null)".utf8)
                }
            } else if conversionsOfC.contains(conversion) {
                let word = argument()._cVarArgEncoding[0]
                if let locale, let localized = localizedNumber(conversion, layout: layout, modifier: modifier, word: word, locale: locale) {
                    result.append(contentsOf: localized)
                } else {
                    result.append(contentsOf: printed(conversion, layout: layout, modifier: modifier, word: word, locale: locale))
                }
            } else {
                // No specifier of the documentation: the characters stay as they are.
                result.append(contentsOf: bytes[index..<cursor])
            }
            index = cursor
        }
        return String(decoding: result, as: UTF8.self)
    }

    /// What `%@` prints for the object whose reference is `word`, the word a variable argument
    /// list holds for it: its description, and `(null)` for no object.
    private static func description(ofObjectAt word: Int, locale: Locale?) -> String {
        guard let reference = UnsafeRawPointer(bitPattern: word) else {
            return "(null)"
        }
        let object = Unmanaged<AnyObject>.fromOpaque(reference).takeUnretainedValue()
        if let locale, let number = object as? NSNumber {
            return number.description(withLocale: locale)
        }
        if let object = object as? NSObjectProtocol {
            // NSString memo H19 and H22: send the locale-aware message to the argument itself.
            let selector = Selector("descriptionWithLocale:")
            if let locale, object.responds(to: selector),
               let description = object.perform(selector, with: NSLocale(localeIdentifier: locale.identifier))?
                   .takeUnretainedValue() as? NSString {
                return description as String
            }
            return object.description
        }
        return String(describing: object)
    }

    /// The integer a variable argument list holds in `word`, narrowed to the size the length
    /// modifier names and extended by its sign when `signed`.
    private static func integer(signed: Bool, modifier: [UInt8], word: Int) -> Int64 {
        if modifier == Array("hh".utf8) {
            return signed ? Int64(Int8(truncatingIfNeeded: word)) : Int64(UInt8(truncatingIfNeeded: word))
        } else if modifier == Array("h".utf8) {
            return signed ? Int64(Int16(truncatingIfNeeded: word)) : Int64(UInt16(truncatingIfNeeded: word))
        } else if modifier.isEmpty {
            return signed ? Int64(Int32(truncatingIfNeeded: word)) : Int64(UInt32(truncatingIfNeeded: word))
        }
        return Int64(word)
    }

    /// The bytes the C library prints for one conversion of printf from the word a variable
    /// argument list holds for its argument. The word is narrowed to the size the length
    /// modifier names, as the C library narrows what it reads.
    private static func printed(_ conversion: UInt8, layout: [UInt8], modifier: [UInt8], word: Int, locale: Locale?) -> [UInt8] {
        let percent = [UInt8(ascii: "%")] + layout
        func filled(_ specifier: [UInt8], _ print: (UnsafeMutablePointer<CChar>?, Int, UnsafePointer<CChar>) -> Int32) -> [UInt8] {
            (specifier + [0]).withUnsafeBufferPointer { text in
                text.withMemoryRebound(to: CChar.self) { text in
                    let length = Int(print(nil, 0, text.baseAddress!))
                    guard length > 0 else {
                        return []
                    }
                    var buffer = [CChar](repeating: 0, count: length + 1)
                    _ = print(&buffer, buffer.count, text.baseAddress!)
                    return buffer.prefix(length).map { UInt8(bitPattern: $0) }
                }
            }
        }
        switch conversion {
        case UInt8(ascii: "d"), UInt8(ascii: "i"), UInt8(ascii: "o"), UInt8(ascii: "u"), UInt8(ascii: "x"), UInt8(ascii: "X"):
            let value = integer(signed: conversion == UInt8(ascii: "d") || conversion == UInt8(ascii: "i"), modifier: modifier, word: word)
            return filled(percent + Array("ll".utf8) + [conversion]) { formatInteger($0, $1, $2, value) }
        case UInt8(ascii: "c"):
            return filled(percent + [conversion]) { formatCharacter($0, $1, $2, Int32(truncatingIfNeeded: word)) }
        case UInt8(ascii: "s"):
            return filled(percent + [conversion]) { formatPointer($0, $1, $2, UnsafeRawPointer(bitPattern: word)) }
        case UInt8(ascii: "p"):
            // A pointer is its address in base 16 after `0x`. The C library prints one that is
            // not null so and writes a word for the null one, which is printed here.
            guard word == 0 else {
                return filled(percent + [conversion]) { formatPointer($0, $1, $2, UnsafeRawPointer(bitPattern: word)) }
            }
            return nullPointer(layout: layout)
        default:
            var bytes = filled(percent + [conversion]) { formatDouble($0, $1, $2, Double(bitPattern: UInt64(UInt(bitPattern: word)))) }
            // __CFStringAppendFormatCore substitutes the radix point after printf sets the width.
            if let point = bytes.firstIndex(of: UInt8(ascii: ".")), let separator = locale?.decimalSeparator {
                bytes.replaceSubrange(point...point, with: separator.utf8)
            }
            return bytes
        }
    }
}

extension String {
    private static func formatFields(_ layout: [UInt8]) -> (flags: [UInt8], width: Int32, precision: Int32?) {
        let flags = Array(layout.prefix { "-+ #0'".utf8.contains($0) })
        let rest = layout.dropFirst(flags.count)
        let widthDigits = rest.prefix { $0 != UInt8(ascii: ".") }
        let width = Int32(String(decoding: widthDigits, as: UTF8.self)) ?? 0
        let precisionText = rest.dropFirst(widthDigits.count)
        let precision = precisionText.isEmpty ? nil : Int32(String(decoding: precisionText.dropFirst(), as: UTF8.self)) ?? 0
        return (flags, width, precision)
    }

    /// The number of a decimal integer or a decimal or scientific floating-point conversion as
    /// the locale writes it; nil for the other conversions, which the locale does not change.
    private static func localizedNumber(_ conversion: UInt8, layout: [UInt8], modifier: [UInt8], word: Int, locale: Locale) -> [UInt8]? {
        let value: LocalizedFormatNumber.NumberValue
        let style: LocalizedFormatNumber.NumberStyle
        switch conversion {
        case UInt8(ascii: "d"), UInt8(ascii: "i"):
            value = .integer(integer(signed: true, modifier: modifier, word: word))
            style = .decimal
        case UInt8(ascii: "u"):
            // The argument read as signed, its 64 bits then taken as unsigned: the simulator
            // writes `%u` of `-1 as Int32` as 2^64 - 1 (format_locale_unsigned_negative).
            value = .unsigned(UInt64(bitPattern: integer(signed: true, modifier: modifier, word: word)))
            style = .decimal
        case UInt8(ascii: "f"), UInt8(ascii: "F"), UInt8(ascii: "e"), UInt8(ascii: "E"), UInt8(ascii: "g"), UInt8(ascii: "G"):
            value = .double(Double(bitPattern: UInt64(UInt(bitPattern: word))))
            switch conversion | 0x20 {
            case UInt8(ascii: "e"): style = .scientific
            case UInt8(ascii: "g"): style = .decimalOrScientific
            default: style = .decimal
            }
        default:
            return nil
        }
        let (flags, width, precision) = formatFields(layout)
        guard let units = LocalizedFormatNumber.localizedNumber(value, style: style, locale: locale, flags: flags, width: width, precision: precision) else {
            fatalError("Unable to format a localized number")
        }
        return Array(String(decoding: units, as: UTF16.self).utf8)
    }

    /// The null pointer as `%p` prints it: `0x`, then as many zeros as the precision asks for
    /// (one without a precision), in the width and on the side the flags name; zeros asked for
    /// by the flag `0` go after the `0x`, and a precision or the flag `-` puts that flag aside.
    private static func nullPointer(layout: [UInt8]) -> [UInt8] {
        var rest = layout[...]
        let flags = rest.prefix { "-+ #0'".utf8.contains($0) }
        rest = rest.dropFirst(flags.count)
        let widthDigits = rest.prefix { $0 != UInt8(ascii: ".") }
        let width = Int(String(decoding: widthDigits, as: UTF8.self)) ?? 0
        rest = rest.dropFirst(widthDigits.count)
        let precision = rest.isEmpty ? nil : Int(String(decoding: rest.dropFirst(), as: UTF8.self)) ?? 0
        let zeros = [UInt8](repeating: UInt8(ascii: "0"), count: precision ?? 1)
        let missing = Swift.max(width - 2 - zeros.count, 0)
        let spaces = [UInt8](repeating: UInt8(ascii: " "), count: missing)
        let prefix = Array("0x".utf8)
        if flags.contains(UInt8(ascii: "-")) {
            return prefix + zeros + spaces
        }
        if flags.contains(UInt8(ascii: "0")), precision == nil {
            return prefix + [UInt8](repeating: UInt8(ascii: "0"), count: missing) + zeros
        }
        return spaces + prefix + zeros
    }
}

@_silgen_name("_NashiFormatInteger")
private func formatInteger(_ buffer: UnsafeMutablePointer<CChar>?, _ capacity: Int, _ specifier: UnsafePointer<CChar>, _ value: Int64) -> Int32

@_silgen_name("_NashiFormatCharacter")
private func formatCharacter(_ buffer: UnsafeMutablePointer<CChar>?, _ capacity: Int, _ specifier: UnsafePointer<CChar>, _ value: Int32) -> Int32

@_silgen_name("_NashiFormatDouble")
private func formatDouble(_ buffer: UnsafeMutablePointer<CChar>?, _ capacity: Int, _ specifier: UnsafePointer<CChar>, _ value: Double) -> Int32

@_silgen_name("_NashiFormatPointer")
private func formatPointer(_ buffer: UnsafeMutablePointer<CChar>?, _ capacity: Int, _ specifier: UnsafePointer<CChar>, _ value: UnsafeRawPointer?) -> Int32

private enum LocalizedFormatNumber {
    static func succeeded(_ status: UErrorCode) -> Bool { status.rawValue <= U_ZERO_ERROR.rawValue }

    /// The text written by an ICU function that fills a buffer and says how much it needed:
    /// called again with the needed capacity where the first one was too small.
    static func filled(_ fill: (UnsafeMutablePointer<UChar>, Int32, inout UErrorCode) -> Int32) -> [UInt16]? {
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
        // Swiss French with Latin digits uses apostrophe grouping and a decimal point (the String oracle's Swiss grouping observation).
        if locale.language.languageCode?.identifier == "fr", locale.region?.identifier == "CH",
           locale.numberingSystem.identifier == "latn" {
            swift_unum_setSymbol(formatter, UNUM_GROUPING_SEPARATOR_SYMBOL, [0x2019], 1, &status)
            swift_unum_setSymbol(formatter, UNUM_DECIMAL_SEPARATOR_SYMBOL, [0x2E], 1, &status)
            guard succeeded(status) else { return nil }
        }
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
