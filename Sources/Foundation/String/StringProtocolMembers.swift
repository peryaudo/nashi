// SPDX-License-Identifier: Apache-2.0
// The members that Foundation adds to String and StringProtocol and that swift-foundation does
// not declare for a build that is not Apple's framework, with the option and transform types they
// take, declared from https://developer.apple.com/documentation/swift/stringprotocol,
// https://developer.apple.com/documentation/swift/string,
// https://developer.apple.com/documentation/foundation/nsstring/enumerationoptions,
// https://developer.apple.com/documentation/foundation/stringtransform and the pages of the members
// (docs/spec/Foundation/String.md). capitalized, data(using:allowLossyConversion:),
// components(separatedBy:) with a string, lineRange(for:), paragraphRange(for:),
// init(data:encoding:), init(bytes:encoding:) and String.Encoding are swift-foundation's;
// init(format:_:) and init(format:arguments:) are in Bridge/StringFormat.swift, the character sets
// in CharacterSet.swift.
//
// As in Apple's overlay of the string class (stdlib/public/Darwin/Foundation/NSStringAPI.swift of
// swiftlang/swift, release 5.4), a member works on the UTF-16 code units of the receiver, and an
// index is the UTF-16 offset from the receiver's start; the engines are those of the string class
// (StringComparison.swift, StringEncodings.swift, StringClusters.swift) and ICU (StringICU.swift).
// The raw values of the enumeration options and of the transforms are those of
// Sources/Foundation/NSString.swift of swiftlang/swift-corelibs-foundation, and the ICU
// identifier of each transform constant that of __CFStringTransformNameMap in
// Sources/CoreFoundation/CFStringTransform.c there.

@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime

extension NSString {
    @frozen
    public struct EnumerationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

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
}

extension String {
    public typealias EnumerationOptions = NSString.EnumerationOptions
}

public struct StringTransform: Hashable, RawRepresentable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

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

// MARK: Indexes

extension StringProtocol {
    var nashiUnits: [UInt16] { Array(utf16) }

    var nashiObject: NSString { String(self)._bridgeToObjectiveC() }

    func nashiOffset(_ index: Index) -> Int {
        utf16.distance(from: startIndex, to: index)
    }

    func nashiIndex(_ offset: Int) -> Index {
        utf16.index(startIndex, offsetBy: offset)
    }

    func nashiOffsets(_ range: Range<Index>) -> Range<Int> {
        nashiOffset(range.lowerBound)..<nashiOffset(range.upperBound)
    }

    func nashiIndexes(_ range: Range<Int>) -> Range<Index> {
        nashiIndex(range.lowerBound)..<nashiIndex(range.upperBound)
    }

    func nashiNSRange(_ range: Range<Index>?) -> NSRange {
        let offsets = range.map(nashiOffsets) ?? 0..<utf16.count
        return NSRange(location: offsets.lowerBound, length: offsets.count)
    }

    func nashiIndexes(_ range: NSRange) -> Range<Index>? {
        range.location == NSNotFound ? nil : nashiIndexes(range.location..<(range.location + range.length))
    }
}

// MARK: Members

extension StringProtocol {
    public func components(separatedBy separator: CharacterSet) -> [String] {
        nashiObject.components(separatedBy: separator)
    }

    public func trimmingCharacters(in set: CharacterSet) -> String {
        nashiObject.trimmingCharacters(in: set)
    }

    public func replacingCharacters<T, R>(in range: R, with replacement: T) -> String
    where T: StringProtocol, R: RangeExpression, R.Bound == String.Index {
        nashiObject.replacingCharacters(in: nashiNSRange(range.relative(to: self)), with: String(replacement))
    }

    public func rangeOfCharacter(from aSet: CharacterSet, options mask: String.CompareOptions = [],
                                 range aRange: Range<Self.Index>? = nil) -> Range<Self.Index>? {
        nashiIndexes(nashiObject.rangeOfCharacter(from: aSet, options: mask, range: nashiNSRange(aRange)))
    }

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

    /// URLEncoder of swiftlang/swift-foundation (FoundationEssentials/URL/URLEncoder.swift): each UTF-8
    /// byte outside the ASCII characters of the set is written as a percent sign and two
    /// capital hexadecimal digits. The path set also escapes a colon before the first slash,
    /// and the host set keeps the brackets around a host that is an IP literal.
    public func addingPercentEncoding(withAllowedCharacters allowedCharacters: CharacterSet) -> String? {
        let bytes = Array(String(self).utf8)
        var output: [UInt8] = []
        func write(_ byte: UInt8, allowed: Bool) {
            if allowed {
                output.append(byte)
            } else {
                let digits = Array("0123456789ABCDEF".utf8)
                output += [UInt8(ascii: "%"), digits[Int(byte >> 4)], digits[Int(byte & 0xF)]]
            }
        }
        var body = bytes[...]
        var closing: UInt8?
        switch allowedCharacters.urlComponent {
        case .path:
            while let byte = body.first, byte != UInt8(ascii: "/") {
                write(byte, allowed: byte != UInt8(ascii: ":") && CharacterSet.URLComponent.path.allows(UInt32(byte)))
                body = body.dropFirst()
            }
        case .host where bytes.count >= 2 && bytes.first == UInt8(ascii: "[") && bytes.last == UInt8(ascii: "]"):
            output.append(UInt8(ascii: "["))
            body = body.dropFirst().dropLast()
            closing = UInt8(ascii: "]")
            for byte in body {
                // The set of a future IP literal is the user set and the colon.
                write(byte, allowed: byte == UInt8(ascii: ":") || CharacterSet.URLComponent.user.allows(UInt32(byte)))
            }
            body = []
        default:
            break
        }
        for byte in body {
            write(byte, allowed: byte < 0x80 && allowedCharacters.holds(UInt32(byte)))
        }
        if let closing {
            output.append(closing)
        }
        return String(decoding: output, as: UTF8.self)
    }

    /// URLEncoder.percentDecode of swift-foundation: every percent sign must begin two
    /// hexadecimal digits, and the decoded bytes must be UTF-8; otherwise nil.
    public var removingPercentEncoding: String? {
        let bytes = Array(String(self).utf8)
        func hex(_ byte: UInt8) -> UInt8? {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): return byte - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): return byte - UInt8(ascii: "a") + 10
            case UInt8(ascii: "A")...UInt8(ascii: "F"): return byte - UInt8(ascii: "A") + 10
            default: return nil
            }
        }
        var output: [UInt8] = []
        var index = 0
        while index < bytes.count {
            guard bytes[index] == UInt8(ascii: "%") else {
                output.append(bytes[index])
                index += 1
                continue
            }
            guard index + 2 < bytes.count, let high = hex(bytes[index + 1]), let low = hex(bytes[index + 2]) else {
                return nil
            }
            output.append(high << 4 | low)
            index += 3
        }
        return String(validating: output, as: UTF8.self)
    }

    public func caseInsensitiveCompare<T>(_ aString: T) -> ComparisonResult where T: StringProtocol {
        nashiObject.compare(String(aString), options: .caseInsensitive, range: NSRange(location: 0, length: utf16.count))
    }

    /// Without a locale as swift-foundation compares (StringUnlocalizedComparison.swift); with
    /// one as the string class compares, a difference decided by the locale's collator, and
    /// `forcedOrdering` dropping `diacriticInsensitive` (CFStringCompareWithOptionsAndLocale).
    public func compare<T>(_ aString: T, options mask: String.CompareOptions = [], range: Range<Self.Index>? = nil,
                           locale: Locale? = nil) -> ComparisonResult where T: StringProtocol {
        guard let locale else {
            return unlocalizedCompare(Substring(self)[range ?? startIndex..<endIndex], Substring(aString), mask)
        }
        let units = nashiUnits, other = Array(aString.utf16)
        let range = range.map(nashiOffsets) ?? 0..<units.count
        var flags = ComparisonFlags(mask)
        flags.turkic = isTurkic(locale)
        if flags.forcedOrdering {
            flags.diacriticInsensitive = false
        }
        var localized: ((Int, Int) -> Int)?
        if let collator = ICU.Collator(locale: locale.identifier) {
            localized = { [flags] index1, index2 in
                let start1 = localizedStart(units, range.lowerBound + index1, from: range.lowerBound)
                let start2 = localizedStart(other, index2, from: 0)
                let (order, equivalent) = collator.compare(units[start1..<range.upperBound], other[start2...], flags)
                return equivalent && !flags.forcedOrdering ? 0 : order < 0 ? -1 : 1
            }
        }
        let order = compareText(StringUnits(units, start: range.lowerBound, count: range.count), StringUnits(other), flags, localized: localized)
        return order < 0 ? .orderedAscending : order > 0 ? .orderedDescending : .orderedSame
    }

    /// The longest start the two strings share, in the receiver's characters: compared one
    /// composed character sequence of each at a time under the options, or one Unicode scalar
    /// of each at a time with `literal`.
    public func commonPrefix<T>(with aString: T, options: String.CompareOptions = []) -> String
    where T: StringProtocol {
        let units = nashiUnits, other = Array(aString.utf16)
        let flags = ComparisonFlags(options)
        let text1 = StringUnits(units), text2 = StringUnits(other)
        var index1 = 0, index2 = 0
        while index1 < units.count && index2 < other.count {
            let piece1: Range<Int>, piece2: Range<Int>
            if flags.nonliteral {
                piece1 = composedRange(of: text1, at: index1, grapheme: false)
                piece2 = composedRange(of: text2, at: index2, grapheme: false)
            } else {
                piece1 = index1..<(index1 + scalar(in: units, at: index1).count)
                piece2 = index2..<(index2 + scalar(in: other, at: index2).count)
            }
            let same = compareText(StringUnits(units, start: piece1.lowerBound, count: piece1.count),
                                   StringUnits(other, start: piece2.lowerBound, count: piece2.count), flags) == 0
            guard same else {
                break
            }
            index1 = piece1.upperBound
            index2 = piece2.upperBound
        }
        return String(decoding: units[..<index1], as: UTF16.self)
    }

    /// CFStringFold: each cluster of characters folded as a comparison with only the
    /// case, diacritic and width options folds it; other options are ignored.
    public func folding(options: String.CompareOptions = [], locale: Locale?) -> String {
        let units = nashiUnits
        var flags = ComparisonFlags([])
        flags.nonliteral = false
        flags.caseInsensitive = options.contains(.caseInsensitive)
        flags.diacriticInsensitive = options.contains(.diacriticInsensitive)
        flags.widthInsensitive = options.contains(.widthInsensitive)
        flags.turkic = locale.map(isTurkic) ?? false
        guard flags.caseInsensitive || flags.diacriticInsensitive || flags.widthInsensitive else {
            return String(self)
        }
        return String(decoding: foldText(units, flags), as: UTF16.self)
    }

    public func lengthOfBytes(using encoding: String.Encoding) -> Int {
        let conversion = StringConversion(encoding, for: "StringProtocol.lengthOfBytes(using:)")
        return conversion.encode(nashiUnits, lossy: false, external: false)?.count ?? 0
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

    public func canBeConverted(to encoding: String.Encoding) -> Bool {
        let conversion = StringConversion(encoding, for: "StringProtocol.canBeConverted(to:)")
        switch conversion {
        case .standard(.utf8), .nonLossyASCII: return true
        default: return conversion.encode(nashiUnits, lossy: false, external: false) != nil
        }
    }

    public func appending(_ other: some StringProtocol) -> String {
        String(self) + String(other)
    }

    public func enumerateLines(invoking body: @escaping (String, inout Bool) -> Void) {
        let units = nashiUnits
        var stop = false
        for line in lines(of: units, in: 0..<units.count, paragraphs: false) {
            body(String(decoding: units[line.contents], as: UTF16.self), &stop)
            if stop {
                break
            }
        }
    }

    public var decomposedStringWithCanonicalMapping: String { normalized(.nfd) }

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

    public func enumerateSubstrings<R>(in range: R, options opts: String.EnumerationOptions = [],
                                       _ body: @escaping (String?, Range<Self.Index>, Range<Self.Index>, inout Bool) -> Void)
    where R: RangeExpression, R.Bound == String.Index {
        let units = nashiUnits
        let bounds = nashiOffsets(range.relative(to: self))
        let locale = opts.contains(.localized) ? Locale.current.identifier : ""
        var pieces = substrings(of: units, in: bounds, kind: opts.rawValue & 0xFF, locale: locale)
        if opts.contains(.reverse) {
            pieces.reverse()
        }
        var stop = false
        for piece in pieces {
            let text = opts.contains(.substringNotRequired) ? nil : String(decoding: units[piece.contents], as: UTF16.self)
            body(text, nashiIndexes(piece.contents), nashiIndexes(piece.enclosing), &stop)
            if stop {
                break
            }
        }
    }

    public func applyingTransform(_ transform: StringTransform, reverse: Bool) -> String? {
        ICU.transliterate(nashiUnits, identifier: Array(transform.icuIdentifier.utf16), reverse: reverse)
            .map { String(decoding: $0, as: UTF16.self) }
    }

    /// The first occurrence of `aString` inside the range, or nil: without a locale as
    /// swift-foundation searches (StringUnlocalizedComparison.swift); with one as the string
    /// class finds it, with the locale's case where it is Turkish or Azerbaijani; with
    /// `regularExpression` as an ICU regular expression.
    public func range<T>(of aString: T, options mask: String.CompareOptions = [], range searchRange: Range<Self.Index>? = nil,
                         locale: Locale? = nil) -> Range<Self.Index>? where T: StringProtocol {
        let units = nashiUnits, wanted = Array(aString.utf16)
        let range = searchRange.map(nashiOffsets) ?? 0..<units.count
        if mask.contains(.regularExpression) {
            return expressionMatches(wanted, in: units, range: range, mask, first: true).first.map { nashiIndexes($0[0]!) }
        }
        guard let locale else {
            let text = Substring(self)[nashiIndexes(range)]
            return unlocalizedRange(of: Substring(aString), in: text, mask).map { nashiIndexes(($0.lowerBound + range.lowerBound)..<($0.upperBound + range.lowerBound)) }
        }
        var flags = ComparisonFlags(mask)
        flags.turkic = isTurkic(locale)
        return findText(units, wanted, in: range, flags).map(nashiIndexes)
    }

    /// Every occurrence of `target` inside the range, each search beginning where the one
    /// before it ended (with `backwards`, ending where it began), replaced; with
    /// `regularExpression` every match, and the replacement a template in which `$n` is the
    /// text of group n and a backslash takes the next character as it is.
    public func replacingOccurrences<Target, Replacement>(of target: Target, with replacement: Replacement, options: String.CompareOptions = [],
                                                          range searchRange: Range<Self.Index>? = nil) -> String where Target: StringProtocol, Replacement: StringProtocol {
        let units = nashiUnits, wanted = Array(target.utf16), inserted = Array(replacement.utf16)
        let range = searchRange.map(nashiOffsets) ?? 0..<units.count
        var found: [(range: Range<Int>, text: [UInt16])] = []
        if options.contains(.regularExpression) {
            for match in expressionMatches(wanted, in: units, range: range, options, first: false) {
                found.append((match[0]!, expandTemplate(inserted, match: match, in: units)))
            }
        } else {
            let flags = ComparisonFlags(options)
            var remaining = range
            while let match = findText(units, wanted, in: remaining, flags), !match.isEmpty {
                found.append((match, inserted))
                remaining = flags.backwards ? remaining.lowerBound..<match.lowerBound : match.upperBound..<remaining.upperBound
            }
            found.sort { $0.range.lowerBound < $1.range.lowerBound }
        }
        var result: [UInt16] = []
        var start = 0
        for match in found {
            result += units[start..<match.range.lowerBound]
            result += match.text
            start = match.range.upperBound
        }
        result += units[start...]
        return String(decoding: result, as: UTF16.self)
    }
}

extension String {
    public init(format: String, locale: Locale?, _ args: any CVarArg...) {
        self = String.filled(format, from: args, locale: locale)
    }

    public init(format: String, locale: Locale?, arguments: [any CVarArg]) {
        self = String.filled(format, from: arguments, locale: locale)
    }
}

// MARK: Engines

/// Whether the locale's language is Turkish or Azerbaijani, which have the Turkic casing of the
/// letter i (_CFStrGetSpecialCaseHandlingLanguageIdentifierForLocale in CFString.c).
private func isTurkic(_ locale: Locale) -> Bool {
    let language = locale.language.languageCode?.identifier
    return language == "tr" || language == "az"
}

/// Where a comparison with a locale begins in a text when the difference was found at
/// `index`: the character before it, and before that every mark or punctuation character
/// outside the CJK blocks (__extendLocationBackward in CFStringUtilities.c).
private func localizedStart(_ units: [UInt16], _ index: Int, from lowerBound: Int) -> Int {
    guard index > lowerBound else {
        return index
    }
    var location = index - 1
    while location > lowerBound {
        let current = units[location]
        let value: UInt32
        let step: Int
        if isLowSurrogate(UInt32(current)) && location - 1 >= lowerBound && isHighSurrogate(UInt32(units[location - 1])) {
            value = scalarOfPair(UInt32(units[location - 1]), UInt32(current))
            step = 2
        } else {
            value = UInt32(current)
            step = 1
        }
        guard isMark(value) || isPunctuation(value), !(value >= 0x2E80 && value < 0xAC00) else {
            break
        }
        location -= step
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
private func foldText(_ units: [UInt16], _ flags: ComparisonFlags) -> [UInt16] {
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

/// The pieces a character ends a line (or a paragraph) at, as getLineStart(_:end:contentsEnd:for:)
/// names them: LF, CR, CR LF, and for lines also U+0085 and U+2028; U+2029 ends both.
func lines(of units: [UInt16], in range: Range<Int>, paragraphs: Bool) -> [(contents: Range<Int>, enclosing: Range<Int>)] {
    var result: [(Range<Int>, Range<Int>)] = []
    var start = range.lowerBound
    var index = range.lowerBound
    while index < range.upperBound {
        let unit = units[index]
        let ends = unit == 0x0A || unit == 0x0D || unit == 0x2029 || (!paragraphs && (unit == 0x85 || unit == 0x2028))
        guard ends else {
            index += 1
            continue
        }
        let end = unit == 0x0D && index + 1 < range.upperBound && units[index + 1] == 0x0A ? index + 2 : index + 1
        result.append((start..<index, start..<end))
        start = end
        index = end
    }
    if start < range.upperBound {
        result.append((start..<range.upperBound, start..<range.upperBound))
    }
    return result
}

/// The pieces of one kind (the low byte of the enumeration options) inside the range: each
/// with the range of its text and the enclosing range, which adds what follows it up to the
/// next piece, and for the first piece also what precedes it.
private func substrings(of units: [UInt16], in range: Range<Int>, kind: UInt, locale: String) -> [(contents: Range<Int>, enclosing: Range<Int>)] {
    switch kind {
    case NSString.EnumerationOptions.byLines.rawValue:
        return lines(of: units, in: range, paragraphs: false)
    case NSString.EnumerationOptions.byParagraphs.rawValue:
        return lines(of: units, in: range, paragraphs: true)
    case NSString.EnumerationOptions.byComposedCharacterSequences.rawValue:
        let text = StringUnits(units, start: range.lowerBound, count: range.count)
        var result: [(Range<Int>, Range<Int>)] = []
        var index = 0
        while index < range.count {
            let piece = composedRange(of: text, at: index, grapheme: false)
            let shifted = (piece.lowerBound + range.lowerBound)..<(piece.upperBound + range.lowerBound)
            result.append((shifted, shifted))
            index = piece.upperBound
        }
        return result
    case NSString.EnumerationOptions.byWords.rawValue, NSString.EnumerationOptions.bySentences.rawValue:
        let sentences = kind == NSString.EnumerationOptions.bySentences.rawValue
        let pieces = ICU.pieces(of: Array(units[range]), sentences ? .sentence : .word, locale: locale)
        let words = pieces.filter { $0.isWord }.map { ($0.range.lowerBound + range.lowerBound)..<($0.range.upperBound + range.lowerBound) }
        var result: [(Range<Int>, Range<Int>)] = []
        for (number, word) in words.enumerated() {
            let start = number == 0 ? range.lowerBound : word.lowerBound
            let end = number + 1 < words.count ? words[number + 1].lowerBound : range.upperBound
            result.append((word, start..<end))
        }
        return result
    default:
        nashiUnimplemented("StringProtocol.enumerateSubstrings(in:options:_:)")
    }
}

/// The runs of code units CFStringNormalize treats one at a time: a character of combining
/// class zero with the characters of other classes after it, and with each character of class
/// zero that canonically composes with the one before it (memo, E16), and the conjoining jamo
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
            || (index > start && ICU.composed(previous, current.value) != nil)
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

/// The matches of the ICU regular expression inside the range: the first with `first`, else
/// every one; `anchored` keeps only matches that follow on from the start of the range.
/// `backwards` does not change which match is found. A pattern ICU does not compile matches
/// nowhere.
private func expressionMatches(_ pattern: [UInt16], in units: [UInt16], range: Range<Int>, _ options: String.CompareOptions,
                               first: Bool) -> [[Range<Int>?]] {
    guard let expression = ICU.Expression(pattern, caseInsensitive: options.contains(.caseInsensitive)) else {
        return []
    }
    return expression.matches(in: units, range: range, anchored: options.contains(.anchored), first: first)
}

/// The text of a replacement template for one match: `$` and the longest run of digits that
/// names a group is that group's text (empty for a group that took no part), and a backslash
/// takes the character after it as it is.
private func expandTemplate(_ template: [UInt16], match: [Range<Int>?], in units: [UInt16]) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    let dollar = UInt16(UInt8(ascii: "$")), backslash = UInt16(UInt8(ascii: "\\"))
    func digit(_ at: Int) -> Int? {
        at < template.count && template[at] >= 0x30 && template[at] <= 0x39 ? Int(template[at] - 0x30) : nil
    }
    while index < template.count {
        let unit = template[index]
        if unit == backslash && index + 1 < template.count {
            result.append(template[index + 1])
            index += 2
        } else if unit == dollar, let firstDigit = digit(index + 1), firstDigit < match.count {
            var group = firstDigit
            var next = index + 2
            while let more = digit(next), group * 10 + more < match.count {
                group = group * 10 + more
                next += 1
            }
            if let groupRange = match[group] {
                result += units[groupRange]
            }
            index = next
        } else {
            result.append(unit)
            index += 1
        }
    }
    return result
}

// MARK: Encodings

/// The encodings of String.Encoding that the members of this file convert to: those of the
/// string class, Windows Latin 1 (the tables of __CFConverterWinLatin1 in
/// Sources/CoreFoundation/CFBuiltinConverters.c), Shift JIS and Japanese EUC (the oracle's
/// tables, StringJapanese.swift), and the non-lossy ASCII, which writes every character. Any other encoding is not implemented.
enum StringConversion {
    case standard(StringEncoding)
    case windows1252, shiftJIS, japaneseEUC, nonLossyASCII

    init(_ encoding: String.Encoding, for api: String) {
        switch encoding {
        case .windowsCP1252: self = .windows1252
        case .shiftJIS: self = .shiftJIS
        case .japaneseEUC: self = .japaneseEUC
        case .nonLossyASCII: self = .nonLossyASCII
        case .ascii, .utf8, .isoLatin1, .macOSRoman, .utf16, .utf16BigEndian, .utf16LittleEndian, .utf32, .utf32BigEndian, .utf32LittleEndian:
            self = .standard(StringEncoding(encoding.rawValue, for: api))
        default:
            nashiUnimplemented(api)
        }
    }

    /// The bytes of the text, or nil where a character cannot be written and `lossy` is false;
    /// a lossy conversion writes a question mark for such a character. The encodings of one
    /// byte per character first compose a letter with the marks after it where the result is
    /// one character the encoding has (__CFToWinLatin1Precompose and its like).
    func encode(_ units: [UInt16], lossy: Bool, external: Bool) -> [UInt8]? {
        switch self {
        case .standard(let encoding):
            switch encoding {
            case .latin1, .macRoman:
                return encodeText(precomposed(units) { $0 <= 0xFFFF && encodeText([UInt16($0)], encoding, lossy: false, external: false) != nil }, encoding,
                                  lossy: lossy, external: external)
            default:
                return encodeText(units, encoding, lossy: lossy, external: external)
            }
        case .windows1252:
            var bytes: [UInt8] = []
            for unit in precomposed(units, { $0 <= 0xFFFF && windows1252Byte(UInt16($0)) != nil }) {
                guard let byte = windows1252Byte(unit) else {
                    guard lossy else {
                        return nil
                    }
                    bytes.append(0x3F)
                    continue
                }
                bytes.append(byte)
            }
            return bytes
        case .shiftJIS:
            return JapaneseTable.shiftJIS.encode(units, lossy: lossy)
        case .japaneseEUC:
            return JapaneseTable.japaneseEUC.encode(units, lossy: lossy)
        case .nonLossyASCII:
            nashiUnimplemented("String.Encoding.nonLossyASCII")
        }
    }

    func decode(_ bytes: UnsafeRawBufferPointer) -> [UInt16]? {
        switch self {
        case .standard(let encoding):
            return decodeText(bytes, encoding)
        case .windows1252:
            var units: [UInt16] = []
            for byte in bytes {
                let unit = byte < 0x80 || byte > 0x9F ? UInt16(byte) : windows1252HighUnits[Int(byte) - 0x80]
                guard unit != 0xFFFD else {
                    return nil
                }
                units.append(unit)
            }
            return units
        case .shiftJIS:
            return JapaneseTable.shiftJIS.decode(bytes)
        case .japaneseEUC:
            return JapaneseTable.japaneseEUC.decode(bytes)
        case .nonLossyASCII:
            nashiUnimplemented("String.Encoding.nonLossyASCII")
        }
    }
}

/// The text with each character composed with the marks after it where that gives one
/// character `encodable` accepts.
private func precomposed(_ units: [UInt16], _ encodable: (UInt32) -> Bool) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    while index < units.count {
        let current = scalar(in: units, at: index)
        var character = current.value
        var end = index + current.count
        do {
            var next = end
            while next < units.count {
                let mark = scalar(in: units, at: next)
                guard ICU.combiningClass(mark.value) != 0, let combined = ICU.composed(character, mark.value) else {
                    break
                }
                character = combined
                next += mark.count
            }
            if encodable(character) {
                end = next
            } else {
                character = current.value
            }
        }
        appendUnits(of: character, to: &result)
        index = end
    }
    return result
}

/// Bytes 0x80 to 0x9F of Windows Latin 1 as code units; U+FFFD marks a byte with no character.
private let windows1252HighUnits: [UInt16] = [
    0x20AC, 0xFFFD, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0xFFFD, 0x017D, 0xFFFD,
    0xFFFD, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0xFFFD, 0x017E, 0x0178,
]

private func windows1252Byte(_ unit: UInt16) -> UInt8? {
    if unit < 0x80 || (unit > 0x9F && unit <= 0xFF) {
        return UInt8(unit)
    }
    guard unit != 0xFFFD, let offset = windows1252HighUnits.firstIndex(of: unit) else {
        return nil
    }
    return UInt8(0x80 + offset)
}

/// swift-foundation sends the conversions it has no code for to this function, which
/// swift-corelibs-foundation replaces on Linux; the target's Foundation replaces it so.
@_dynamicReplacement(for: _cfStringEncodingConvert(string:using:allowLossyConversion:))
func nashiStringEncodingConvert(string: String, using encoding: UInt, allowLossyConversion: Bool) -> Data? {
    let conversion = StringConversion(String.Encoding(rawValue: encoding), for: "StringProtocol.data(using:allowLossyConversion:)")
    return conversion.encode(Array(string.utf16), lossy: allowLossyConversion, external: true).map { Data($0) }
}

@_dynamicReplacement(for: _cfMakeStringFromBytes(_:encoding:))
func nashiMakeStringFromBytes(_ bytes: UnsafeBufferPointer<UInt8>, encoding: UInt) -> String? {
    let conversion = StringConversion(String.Encoding(rawValue: encoding), for: "String.init(bytes:encoding:)")
    return conversion.decode(UnsafeRawBufferPointer(bytes)).map { String(decoding: $0, as: UTF16.self) }
}
