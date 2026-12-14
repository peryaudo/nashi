// SPDX-License-Identifier: Apache-2.0
// The two initializers of String that fill a format string from arguments,
// https://developer.apple.com/documentation/swift/string/init(format:_:) and
// https://developer.apple.com/documentation/swift/string/init(format:arguments:), with the
// specifiers of
// https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/formatSpecifiers.html
// (docs/spec/Foundation/String.md, "Format initializers"): those of printf, which the C library
// formats one at a time (StringFormatSupport.m), `%@` for the description of an object, `%C` and `%S` for UTF-16, and
// `n$` for an argument by its position. A width on `%@` is not applied and a specifier the
// format ends in is left out, as that memo says. Locale-aware numbers use LocalizedFormatNumber,
// following __CFStringAppendFormatCore and __CFStringFormatLocalizedNumber in
// Sources/CoreFoundation/CFString.c of swiftlang/swift-corelibs-foundation.

import ObjectiveC
import Glibc
import FoundationEssentials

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
        filled(format, wordAt: { position, _ in arguments[position]._cVarArgEncoding[0] },
               describeObject: { description(ofObjectAt: $0, locale: locale) }, locale: locale,
               plural: { LocalizedPluralFormat.lookup(format) })
    }

    internal enum FormatArgument {
        case integerOrPointer, floating, object
    }

    /// A nil word lets a caller discover the argument layout without rendering conversions.
    internal static func filled(
        _ format: String,
        wordAt: (Int, FormatArgument) -> Int?,
        describeObject: (Int) -> String,
        locale: Locale? = nil,
        plural: () -> LocalizedPluralFormat? = { nil },
        startingAt firstArgument: Int = 0
    ) -> String {
        let bytes = Array(format.utf8)
        var result: [UInt8] = []
        var units: [UInt16] = []
        // Keep adjacent UTF-16 conversions together until both halves of
        // a surrogate pair are available.
        func flushBytes() {
            units += String(decoding: result, as: UTF8.self).utf16
            result.removeAll(keepingCapacity: true)
        }
        var index = 0
        var taken = firstArgument

        func isDigit(_ at: Int) -> Bool {
            at < bytes.count && bytes[at] >= UInt8(ascii: "0") && bytes[at] <= UInt8(ascii: "9")
        }
        func nextPosition() -> Int {
            defer { taken += 1 }
            return taken
        }

        // n$ can select the conversion's value or either * field.
        func position(_ cursor: inout Int) -> Int? {
            var end = cursor
            while isDigit(end) {
                end += 1
            }
            guard end > cursor, end < bytes.count, bytes[end] == UInt8(ascii: "$"),
                  let number = Int(String(decoding: bytes[cursor..<end], as: UTF8.self)), number > 0 else {
                return nil
            }
            cursor = end + 1
            return number - 1
        }

        while index < bytes.count {
            guard bytes[index] == UInt8(ascii: "%") else {
                result.append(bytes[index])
                index += 1
                continue
            }
            var cursor = index + 1
            let valuePosition = position(&cursor)
            if bytes[cursor...].starts(with: "#@".utf8),
               let end = bytes[(cursor + 2)...].firstIndex(of: UInt8(ascii: "@")) {
                let name = String(decoding: bytes[(cursor + 2)..<end], as: UTF8.self)
                if let rule = plural()?.rules[name] {
                    let argument = valuePosition ?? nextPosition()
                    if let word = wordAt(argument, rule.argumentKind) {
                        let pattern = rule.pattern(for: word, locale: locale ?? .current)
                        let replacement = pattern.map {
                            filled($0, wordAt: wordAt, describeObject: describeObject,
                                   locale: locale, startingAt: argument)
                        } ?? "(null)"
                        result.append(contentsOf: replacement.utf8)
                    }
                } else {
                    result.append(contentsOf: bytes[index...end])
                }
                index = end + 1
                continue
            }
            // Flags, width and precision, as text; `*` takes each from the arguments.
            var layout: [UInt8] = []
            var negativeDynamicWidth = false
            while cursor < bytes.count, "-+ #0'".utf8.contains(bytes[cursor]) {
                layout.append(bytes[cursor])
                cursor += 1
            }
            if cursor < bytes.count, bytes[cursor] == UInt8(ascii: "*") {
                cursor += 1
                let width = Int32(truncatingIfNeeded: wordAt(position(&cursor) ?? nextPosition(), .integerOrPointer) ?? 0)
                negativeDynamicWidth = width < 0
                if negativeDynamicWidth {
                    layout.append(UInt8(ascii: "-"))
                }
                layout.append(contentsOf: String(width.magnitude).utf8)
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
                    cursor += 1
                    let precision = Int32(truncatingIfNeeded: wordAt(position(&cursor) ?? nextPosition(), .integerOrPointer) ?? 0)
                    if precision >= 0 {
                        layout.append(contentsOf: ".\(precision)".utf8)
                    }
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
            if conversion == UInt8(ascii: "%") {
                result.append(conversion)
            } else if "@CS".utf8.contains(conversion) || conversionsOfC.contains(conversion) {
                let kind: FormatArgument
                switch conversion {
                case UInt8(ascii: "@"): kind = .object
                case _ where "fFeEgGaA".utf8.contains(conversion): kind = .floating
                default: kind = .integerOrPointer
                }
                if let word = wordAt(valuePosition ?? nextPosition(), kind) {
                    switch conversion {
                    case UInt8(ascii: "@"):
                        result.append(contentsOf: describeObject(word).utf8)
                    case UInt8(ascii: "C"):
                        flushBytes()
                        units.append(UInt16(truncatingIfNeeded: word))
                    case UInt8(ascii: "S"):
                        flushBytes()
                        appendUTF16String(word, layout: layout, to: &units)
                    default:
                        if let locale, let localized = localizedNumber(
                            conversion, layout: layout, modifier: modifier, word: word, locale: locale,
                            negativeStarWidth: negativeDynamicWidth
                        ) {
                            result.append(contentsOf: localized)
                        } else {
                            result.append(contentsOf: printed(conversion, layout: layout, modifier: modifier, word: word, locale: locale))
                        }
                    }
                }
            } else {
                // No specifier of the documentation: the characters stay as they are.
                result.append(contentsOf: bytes[index..<cursor])
            }
            index = cursor
        }
        if units.isEmpty {
            return String(decoding: result, as: UTF8.self)
        }
        flushBytes()
        return String(decoding: units, as: UTF16.self)
    }

    /// What `%@` prints for the object whose reference is `word`, the word a variable argument
    /// list holds for it: its description, and `(null)` for no object.
    internal static func description(ofObjectAt word: Int, locale: Locale? = nil) -> String {
        guard let reference = UnsafeRawPointer(bitPattern: word) else {
            return "(null)"
        }
        let object = Unmanaged<AnyObject>.fromOpaque(reference).takeUnretainedValue()
        if let locale, let number = object as? NSNumber {
            return number.description(withLocale: locale)
        }
        if let object = object as? NSObjectProtocol {
            // NSString memo H19 and H22–H24: pass the locale, including nil, to the argument itself.
            let selector = #selector(NSNumber.description(withLocale:))
            if object.responds(to: selector),
               let description = object.perform(selector, with: locale.map { NSLocale(localeIdentifier: $0.identifier) })?
                   .takeUnretainedValue() as? NSString {
                return description as String
            }
            return object.description
        }
        return String(describing: object)
    }

    /// The integer a variable argument list holds in `word`, narrowed to the size the length
    /// modifier names and extended by its sign when `signed`.
    static func integer(signed: Bool, modifier: [UInt8], word: Int) -> Int64 {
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
            // CFStringAppendCString stops at the first zero in this field (String memo X19).
            let bytes = filled(percent + [conversion]) { formatCharacter($0, $1, $2, Int32(truncatingIfNeeded: word)) }
            return Array(String(decoding: bytes.prefix { $0 != 0 }.map(UInt16.init), as: UTF16.self).utf8)
        case UInt8(ascii: "s"):
            guard let pointer = UnsafeRawPointer(bitPattern: word) else {
                return Array("(null)".utf8)
            }
            let bytes = filled(percent + [conversion]) { formatPointer($0, $1, $2, pointer) }
            // CFString's C-string field uses the reference-string Mac Roman encoding.
            let units = bytes.withUnsafeBytes { decodeText($0, .macRoman)! }
            return Array(String(decoding: units, as: UTF16.self).utf8)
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
            if let locale, let point = bytes.firstIndex(of: UInt8(ascii: ".")) {
                if let separator = locale.decimalSeparator {
                    bytes.replaceSubrange(point...point, with: separator.utf8)
                }
            }
            return bytes
        }
    }
}

extension String {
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

    /// CFFormatUnicharsType in __CFStringAppendFormatCore measures both
    /// the input limit and the padded field in UTF-16 code units.
    private static func appendUTF16String(_ word: Int, layout: [UInt8], to output: inout [UInt16]) {
        guard let pointer = UnsafePointer<UInt16>(bitPattern: word) else {
            output += "(null)".utf16
            return
        }
        let (flags, width, precision) = formatFields(layout)
        let limit = precision.map(Int.init) ?? Int.max
        var count = 0
        while count < limit && pointer[count] != 0 {
            count += 1
        }
        let padding = repeatElement(UInt16(0x20), count: Swift.max(0, Int(width) - count))
        let left = flags.contains(UInt8(ascii: "-"))
        if !left { output += padding }
        output += UnsafeBufferPointer(start: pointer, count: count)
        if left { output += padding }
    }

    /// The number of a decimal integer or a decimal or scientific floating-point conversion as
    /// the locale writes it; nil for the other conversions, which the locale does not change.
    private static func localizedNumber(
        _ conversion: UInt8, layout: [UInt8], modifier: [UInt8], word: Int, locale: Locale,
        negativeStarWidth: Bool
    ) -> [UInt8]? {
        let (flags, width, precision) = formatFields(layout)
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
        // Localized numbers omit a negative star width (String memo X4).
        return LocalizedFormatNumber.localizedNumber(value, style: style, locale: locale, flags: flags,
                                                      width: negativeStarWidth ? 0 : width, precision: precision)
            .map { Array(String(decoding: $0, as: UTF16.self).utf8) }
    }
}
