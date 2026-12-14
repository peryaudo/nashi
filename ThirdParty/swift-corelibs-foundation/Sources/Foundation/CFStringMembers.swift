// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE:
// `Sources/CoreFoundation/CFStringTransform.c` (transliterator names),
// `Sources/CoreFoundation/CFUniChar.c` (newlines),
// `Sources/CoreFoundation/CFString.c` (folding and normalization),
// `Sources/CoreFoundation/CFStringUtilities.c` (localized comparison),
// `Sources/CoreFoundation/CFStringEncodings.c` (non-lossy ASCII escape widths).
// Changed by Nashi to use Swift code unit arrays, the module's comparison flags
// and the ICU services of StringICU.swift.

func isNewlineScalar(_ scalar: UInt32) -> Bool {
    return (scalar >= 0x0A && scalar <= 0x0D) || scalar == 0x85 || scalar == 0x2028 || scalar == 0x2029
}

extension StringTransform {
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

    /// CFStringGetMaximumSizeForEncoding: the length in code units times 3 for UTF-8, 2 for
    /// UTF-16 and Shift JIS (maximumLengthOfBytes_shift_jis), 3 for Japanese EUC
    /// (maximumLengthOfBytes_euc_jp), 4 for UTF-32, 6 for non-lossy ASCII, and 1 for single-byte encodings.
    public func maximumLengthOfBytes(using encoding: String.Encoding) -> Int {
        let count = utf16.count
        switch StringConversion(encoding, for: "StringProtocol.maximumLengthOfBytes(using:)") {
        case .standard(.utf8): return count * 3
        case .standard(.utf16): return count * 2
        case .standard(.utf32): return count * 4
        case .standard: return count
        case .nonLossyASCII: return count * 6
        case .legacy(let encoding): return count * encoding.maximumBytesPerUnit
        }
    }

    public var precomposedStringWithCanonicalMapping: String {
        String(decoding: ICU.normalizeCanonicalSegments(nashiUnits), as: UTF16.self)
    }

    public var decomposedStringWithCompatibilityMapping: String { normalized(.nfkd) }

    public var precomposedStringWithCompatibilityMapping: String {
        String(decoding: ICU.normalizeCompatibilitySegments(nashiUnits), as: UTF16.self)
    }

    private func normalized(_ form: ICU.Form) -> String {
        String(decoding: ICU.normalize(nashiUnits[...], form), as: UTF16.self)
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
