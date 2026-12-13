// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE:
// `Sources/Foundation/NSString.swift` (enumeration and transform constants),
// `Sources/CoreFoundation/CFStringTransform.c` (transliterator names),
// `Sources/CoreFoundation/CFUniChar.c` (newlines),
// `Sources/CoreFoundation/CFString.c` (padding, folding, normalization and formatting),
// `Sources/CoreFoundation/CFStringEncodings.c` (non-lossy ASCII length),
// `Sources/CoreFoundation/CFStringUtilities.c` (localized comparison) and
// `Sources/CoreFoundation/CFBuiltinConverters.c` (Windows Latin 1 and combining characters),
// `Sources/CoreFoundation/CFStringEncodingConverter.c` (Latin precomposition and substitution).
// Changed by Nashi to use Swift code unit arrays, the module's comparison flags
// and the ICU services of StringICU.swift.

internal import NashiRuntime

func isNewlineScalar(_ scalar: UInt32) -> Bool {
    return (scalar >= 0x0A && scalar <= 0x0D) || scalar == 0x85 || scalar == 0x2028 || scalar == 0x2029
}

extension NSString.EnumerationOptions {
    /// The kind of pieces is the low byte, a number; the flags are bits above it.
    public static var byLines: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 0) }

    public static var byParagraphs: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 1) }

    public static var byComposedCharacterSequences: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 2) }

    public static var byWords: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 3) }

    public static var bySentences: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 4) }

    public static var reverse: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 1 << 8) }

    public static var substringNotRequired: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 1 << 9) }

    public static var localized: NSString.EnumerationOptions { NSString.EnumerationOptions(rawValue: 1 << 10) }
}

extension StringTransform {
    public static var stripDiacritics: StringTransform { StringTransform(")kCFStringTransformStripDiacritics") }

    public static var stripCombiningMarks: StringTransform { StringTransform(")kCFStringTransformStripCombiningMarks") }

    public static var toLatin: StringTransform { StringTransform(")kCFStringTransformToLatin") }

    public static var toXMLHex: StringTransform { StringTransform(")kCFStringTransformToXMLHex") }

    public static var toUnicodeName: StringTransform { StringTransform(")kCFStringTransformToUnicodeName") }

    public static var latinToKatakana: StringTransform { StringTransform(")kCFStringTransformLatinKatakana") }

    public static var hiraganaToKatakana: StringTransform { StringTransform(")kCFStringTransformHiraganaKatakana") }

    public static var fullwidthToHalfwidth: StringTransform { StringTransform(")kCFStringTransformFullwidthHalfwidth") }

    public static var latinToArabic: StringTransform { StringTransform(")kCFStringTransformLatinArabic") }

    public static var latinToCyrillic: StringTransform { StringTransform(")kCFStringTransformLatinCyrillic") }

    public static var latinToGreek: StringTransform { StringTransform(")kCFStringTransformLatinGreek") }

    public static var latinToHangul: StringTransform { StringTransform(")kCFStringTransformLatinHangul") }

    public static var latinToHebrew: StringTransform { StringTransform(")kCFStringTransformLatinHebrew") }

    public static var latinToHiragana: StringTransform { StringTransform(")kCFStringTransformLatinHiragana") }

    public static var latinToThai: StringTransform { StringTransform(")kCFStringTransformLatinThai") }

    public static var mandarinToLatin: StringTransform { StringTransform(")kCFStringTransformMandarinLatin") }

    /// The ICU transliterator a value names: the one of a constant, else the raw value itself.
    var icuIdentifier: String {
        switch rawValue {
        case ")kCFStringTransformStripCombiningMarks": return "NFD; [:Mn:] Remove; NFC"
        case ")kCFStringTransformToLatin": return "Any-Latin"
        case ")kCFStringTransformFullwidthHalfwidth": return "Fullwidth-Halfwidth"
        case ")kCFStringTransformLatinKatakana": return "Latin-Katakana"
        case ")kCFStringTransformHiraganaKatakana": return "Hiragana-Katakana"
        case ")kCFStringTransformLatinHiragana": return "Latin-Hiragana"
        case ")kCFStringTransformMandarinLatin": return "Han-Latin"
        case ")kCFStringTransformLatinHangul": return "Latin-Hangul"
        case ")kCFStringTransformLatinArabic": return "Latin-Arabic"
        case ")kCFStringTransformLatinHebrew": return "Latin-Hebrew"
        case ")kCFStringTransformLatinThai": return "Latin-Thai"
        case ")kCFStringTransformLatinCyrillic": return "Latin-Cyrillic"
        case ")kCFStringTransformLatinGreek": return "Latin-Greek"
        case ")kCFStringTransformToXMLHex": return "[^[:ASCII:]-[:C:]]; Any-Hex/XML"
        case ")kCFStringTransformToUnicodeName": return "[^[:ASCII:]-[:C:]]; Any-Name"
        case ")kCFStringTransformStripDiacritics": return "NFD; [[[:Mn:]&[:Diacritic:]]-[:Grapheme_Link:]-[:ccc=0:]-[:ccc=8:]-[\\u0338]] Remove; NFC"
        default: return rawValue
        }
    }
}

extension StringProtocol {
    /// CFStringPad: a shorter length cuts code units off the end; a longer one appends code
    /// units of the pad string from `padIndex` on, wrapping around. A pad index outside the pad
    /// string raises an exception by the page, which is not implemented.
    public func padding<T>(toLength newLength: Int, withPad padString: T, startingAt padIndex: Int) -> String
    where T: StringProtocol {
        let units = nashiUnits
        guard newLength >= 0 else {
            nashiUnimplemented("StringProtocol.padding(toLength:withPad:startingAt:)")
        }
        guard newLength > units.count else {
            return String(decoding: units.prefix(newLength), as: UTF16.self)
        }
        let pad = Array(padString.utf16)
        guard padIndex >= 0 && padIndex < pad.count else {
            nashiUnimplemented("StringProtocol.padding(toLength:withPad:startingAt:)")
        }
        var result = units
        var next = padIndex
        while result.count < newLength {
            result.append(pad[next])
            next = (next + 1) % pad.count
        }
        return String(decoding: result, as: UTF16.self)
    }

    /// CFStringGetMaximumSizeForEncoding: the length in code units times 3 for UTF-8, 2 for
    /// UTF-16 and Shift JIS (maximumLengthOfBytes_shift_jis), 3 for Japanese EUC
    /// (maximumLengthOfBytes_euc_jp), 4 for UTF-32, 6 for non-lossy ASCII, and 1 for every
    /// other encoding.
    public func maximumLengthOfBytes(using encoding: String.Encoding) -> Int {
        let count = utf16.count
        switch StringConversion(encoding, for: "StringProtocol.maximumLengthOfBytes(using:)") {
        case .standard(.utf8): return count * 3
        case .standard(.utf16): return count * 2
        case .standard(.utf32): return count * 4
        case .standard, .windows1252: return count
        case .shiftJIS: return count * 2
        case .japaneseEUC: return count * 3
        case .nonLossyASCII: return count * 6
        }
    }

    /// __CFStringEncodeByteStream counts escapes separately for each UTF-16 unit.
    func nonLossyASCIILength() -> Int {
        utf16.reduce(0) { length, unit in
            switch unit {
            case 0x5C: return length + 2
            case 0x20...0x7E, 0x09, 0x0A, 0x0D: return length + 1
            case 0...0xFF: return length + 4
            default: return length + 6
            }
        }
    }

    public var precomposedStringWithCanonicalMapping: String { normalized(.nfc) }

    public var decomposedStringWithCompatibilityMapping: String { normalized(.nfkd) }

    public var precomposedStringWithCompatibilityMapping: String { normalized(.nfkc) }

    /// CFStringNormalize normalizes each character with the marks that follow it on its own,
    /// so a mark that a compatibility mapping makes from a character of class zero is not
    /// composed with the character before it.
    private func normalized(_ form: ICU.Form) -> String {
        let units = nashiUnits
        var result: [UInt16] = []
        for cluster in normalizationClusters(units) {
            result += ICU.normalize(units[cluster], form)
        }
        return String(decoding: result, as: UTF16.self)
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

    /// CFFormatUnicharsType in __CFStringAppendFormatCore measures both
    /// the input limit and the padded field in UTF-16 code units.
    static func appendUTF16String(_ word: Int, layout: [UInt8], to output: inout [UInt16]) {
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
    static func localizedNumber(_ conversion: UInt8, layout: [UInt8], modifier: [UInt8], word: Int, locale: Locale) -> [UInt8]? {
        if Locale.Components(identifier: locale.identifier).numberingSystem == .latn,
           locale.decimalSeparator == nil, locale.groupingSeparator == nil {
            return nil
        }
        let (flags, width, precision) = formatFields(layout)
        let value: ICU.NumberValue
        let style: ICU.NumberStyle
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
        return ICU.localizedNumber(value, style: style, locale: locale, flags: flags, width: width, precision: precision)
            .map { Array(String(decoding: $0, as: UTF16.self).utf8) }
    }
}

/// Where a comparison with a locale begins in a text when the difference was found at
/// `index`: the character before it, and before that every mark or punctuation character
/// outside the CJK blocks (__extendLocationBackward in CFStringUtilities.c).
func localizedStart(_ units: [UInt16], _ index: Int, from lowerBound: Int) -> Int {
    var location = index
    while location > lowerBound {
        guard location - lowerBound > 1 else { return lowerBound }
        let (value, step) = scalar(in: units, before: location)
        location -= step
        guard isMark(value) || isPunctuation(value), !(value >= 0x2E80 && value < 0xAC00) else {
            break
        }
    }
    return location
}

private func isPunctuation(_ scalar: UInt32) -> Bool {
    switch Unicode.Scalar(scalar)?.properties.generalCategory {
    case .connectorPunctuation, .dashPunctuation, .openPunctuation, .closePunctuation, .initialPunctuation, .finalPunctuation, .otherPunctuation:
        return true
    default:
        return false
    }
}

/// The text with each cluster of characters replaced by what a comparison under the flags
/// folds it to; ASCII outside the diacritic option and a Turkic locale only lowers capitals
/// (CFStringFold in CFString.c).
func foldText(_ units: [UInt16], _ flags: ComparisonFlags) -> [UInt16] {
    let text = StringUnits(units)
    var result: [UInt16] = []
    var index = 0
    while index < units.count {
        let unit = UInt32(units[index])
        if !flags.turkic && unit < 0x80 && !flags.diacriticInsensitive {
            result.append(flags.caseInsensitive && unit >= 0x41 && unit <= 0x5A ? UInt16(unit + 0x20) : UInt16(unit))
            index += 1
            continue
        }
        let folded = foldCluster(unit, text, index, flags)
        guard !folded.characters.isEmpty else {
            result.append(UInt16(unit))
            index += 1
            continue
        }
        for character in folded.characters {
            appendUnits(of: character, to: &result)
        }
        index += folded.used
    }
    return result
}

/// The runs of code units CFStringNormalize treats one at a time: a character of combining
/// class zero with the characters of other classes after it, and with each character of class
/// zero that is a composable non-base character (memo, E16), and the conjoining jamo
/// of one Hangul syllable, a leading consonant with its vowel and trailing consonant.
private func normalizationClusters(_ units: [UInt16]) -> [Range<Int>] {
    var result: [Range<Int>] = []
    var start = 0
    var index = 0
    var previous: UInt32 = 0
    while index < units.count {
        let current = scalar(in: units, at: index)
        let joins = ICU.combiningClass(current.value) != 0
            || (current.value >= 0x1161 && current.value <= 0x1175 && previous >= 0x1100 && previous <= 0x1112)
            || (current.value >= 0x11A8 && current.value <= 0x11C2 && previous >= 0x1161 && previous <= 0x1175 && index - start == 2)
            || (index > start && isMark(current.value) && ICU.composed(previous, current.value) != nil)
        if index > start && !joins {
            result.append(start..<index)
            start = index
        }
        previous = current.value
        index += current.count
    }
    if start < units.count {
        result.append(start..<units.count)
    }
    return result
}

/// CFStringEncodingIsValidCombiningCharacterForLatin1, shared by ISO Latin 1,
/// Windows Latin 1 and Mac Roman. Only these marks trigger precomposition.
private let latinCombiningBitmap: [UInt32] = [0xFBB94010, 0x01800000, 0]

private func isLatinCombiningMark(_ unit: UInt16) -> Bool {
    guard unit >= 0x300 && unit < 0x360 else { return false }
    let bit = Int(unit - 0x300)
    return latinCombiningBitmap[bit / 32] & (1 << (31 - bit % 32)) != 0
}

/// CFStringEncodingUnicodeToBytes backs up over the preceding unit when it
/// encounters a Latin combining mark. A failed composition takes one loss
/// byte for the entire run. Other unencodable units each take their own.
func latinBytes(_ units: [UInt16], lossy: Bool, encode: (UInt16) -> UInt8?) -> [UInt8]? {
    var bytes: [UInt8] = []
    bytes.reserveCapacity(units.count)
    var index = 0
    while index < units.count {
        var character = units[index]
        index += 1
        if index < units.count && isLatinCombiningMark(units[index]) {
            var end = index
            while end < units.count, isMark(UInt32(units[end])),
                  let composed = ICU.composed(UInt32(character), UInt32(units[end])),
                  let unit = UInt16(exactly: composed) {
                character = unit
                end += 1
            }
            if end > index, let byte = encode(character) {
                guard end == units.count || !isLatinCombiningMark(units[end]) else { return nil }
                bytes.append(byte)
                index = end
                continue
            }
            guard lossy else { return nil }
            while index < units.count && isLatinCombiningMark(units[index]) {
                index += 1
            }
            bytes.append(0x3F)
        } else if let byte = encode(character) {
            bytes.append(byte)
        } else if lossy {
            bytes.append(0x3F)
        } else {
            return nil
        }
    }
    return bytes
}

/// Bytes 0x80 to 0x9F of Windows Latin 1 as code units; U+FFFD marks a byte with no character.
let windows1252HighUnits: [UInt16] = [
    0x20AC, 0xFFFD, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0xFFFD, 0x017D, 0xFFFD,
    0xFFFD, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0xFFFD, 0x017E, 0x0178,
]

func windows1252Byte(_ unit: UInt16) -> UInt8? {
    if unit < 0x80 || (unit > 0x9F && unit <= 0xFF) {
        return UInt8(unit)
    }
    guard unit != 0xFFFD, let offset = windows1252HighUnits.firstIndex(of: unit) else {
        return nil
    }
    return UInt8(0x80 + offset)
}
