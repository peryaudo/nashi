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
// Indexes use UTF-16 offsets from the receiver's start (swiftlang/swift, release 5.4,
// stdlib/public/Darwin/Foundation/NSStringAPI.swift). The normalization helpers are in
// CFStringMembers.swift and StringNormalization.swift, the URL operations in
// StringPercentEncoding.swift.

@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime

extension NSString {
    @frozen
    public struct EnumerationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }
    }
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

    @available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, *)
    public static var byCaretPositions: NSString.EnumerationOptions {
        nashiUnimplemented("NSString.EnumerationOptions.byCaretPositions")
    }

    @available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, *)
    public static var byDeletionClusters: NSString.EnumerationOptions {
        nashiUnimplemented("NSString.EnumerationOptions.byDeletionClusters")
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
}

// Supply the Core Foundation scalar operations used by swift-foundation's comparison.
extension Unicode.Scalar {
    @_dynamicReplacement(for: _toHalfWidth())
    func nashiHalfWidth() -> Self {
        guard (0xFF00..<0xFFEF).contains(value) else { return self }
        return Unicode.Scalar(narrowForm(value)) ?? self
    }

    @_dynamicReplacement(for: _stripDiacritics())
    func nashiStripDiacritics() -> Self {
        guard let first = canonicalDecomposition(value)?.first, first < 0x0510 else { return self }
        return Unicode.Scalar(first) ?? self
    }

    @_dynamicReplacement(for: _caseFoldMapping)
    var nashiCaseFoldMapping: String {
        guard let folded = caseFolding(value) else { return String(self) }
        return String(String.UnicodeScalarView(folded.compactMap(Unicode.Scalar.init)))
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

    public func components(separatedBy separator: CharacterSet) -> [String] {
        nashiObject.components(where: separator.holds)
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
        let text = Substring(self)
        let scalars = (aRange.map { text[$0] } ?? text).unicodeScalars
        return scalars._rangeOfCharacter(anchored: mask.contains(.anchored),
                                         backwards: mask.contains(.backwards),
                                         matchingPredicate: aSet.contains)
    }

    @available(iOS 9.0, macOS 10.11, macCatalyst 9.0, tvOS 9.0, watchOS 2.0, visionOS 1.0, *)
    public func localizedStandardContains<T>(_ string: T) -> Bool where T: StringProtocol {
        guard !isEmpty, !string.isEmpty else { return false }
        return range(of: string, options: [.caseInsensitive, .diacriticInsensitive], locale: .current) != nil
    }

    public func caseInsensitiveCompare<T>(_ aString: T) -> ComparisonResult where T: StringProtocol {
        compare(aString, options: .caseInsensitive)
    }

    /// Without a locale as swift-foundation compares; with
    /// one as the string class compares, a difference decided by the locale's collator, and
    /// `forcedOrdering` dropping `diacriticInsensitive` (CFStringCompareWithOptionsAndLocale).
    public func compare<T>(_ aString: T, options mask: String.CompareOptions = [], range: Range<Self.Index>? = nil,
                           locale: Locale? = nil) -> ComparisonResult where T: StringProtocol {
        guard let locale else {
            return Substring(self)[range ?? startIndex..<endIndex]._unlocalizedCompare(other: Substring(aString), options: mask)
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
        if case .nonLossyASCII = conversion {
            return nonLossyASCIILength()
        }
        return strictByteCount(using: encoding) ?? 0
    }

    public func canBeConverted(to encoding: String.Encoding) -> Bool {
        let conversion = StringConversion(encoding, for: "StringProtocol.canBeConverted(to:)")
        switch conversion {
        case .standard(.utf8), .nonLossyASCII: return true
        default: return strictByteCount(using: encoding) != nil
        }
    }

    private func strictByteCount(using encoding: String.Encoding) -> Int? {
        switch encoding {
        case .utf16: return utf16.count * 2
        case .utf32: return unicodeScalars.count * 4
        default: break
        }
        return data(using: encoding, allowLossyConversion: false)?.count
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
    /// swift-foundation searches; with one as the string
    /// class finds it, with the same locale casing as folding. Regular expressions use ICU.
    public func range<T>(of aString: T, options mask: String.CompareOptions = [], range searchRange: Range<Self.Index>? = nil,
                         locale: Locale? = nil) -> Range<Self.Index>? where T: StringProtocol {
        let units = nashiUnits, wanted = Array(aString.utf16)
        let range = searchRange.map(nashiOffsets) ?? 0..<units.count
        if mask.contains(.regularExpression) {
            let matches = expressionMatches(wanted, in: units, range: range, mask, first: true)
            guard let match = matches.first, let bounds = match[0] else { return nil }
            return nashiIndexes(bounds)
        }
        guard let locale else {
            let text = Substring(self)[nashiIndexes(range)]
            return try? text._range(of: Substring(aString), options: mask)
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
        let range = searchRange.map(nashiOffsets) ?? 0..<utf16.count
        guard options.contains(.regularExpression) else {
            return nashiObject.replacingOccurrences(
                of: String(target), with: String(replacement), options: options,
                range: NSRange(location: range.lowerBound, length: range.count))
        }

        let units = nashiUnits, wanted = Array(target.utf16), inserted = Array(replacement.utf16)
        // Regex replacement uses only anchoring and case insensitivity (String memo X24).
        let matches = expressionMatches(wanted, in: units, range: range, options, first: false)
        var result: [UInt16] = []
        var start = 0
        for match in matches {
            let bounds = match[0]!
            result += units[start..<bounds.lowerBound]
            result += expandTemplate(inserted, match: match, in: units)
            start = bounds.upperBound
        }
        result += units[start...]
        return String(decoding: result, as: UTF16.self)
    }
}

// MARK: Engines

/// Turkic casing follows the language code prefix, including in three-letter codes
/// (docs/spec/Foundation/String.md, E18).
private func isTurkic(_ locale: Locale) -> Bool {
    guard let language = locale.language.languageCode?.identifier else {
        return false
    }
    return language.hasPrefix("tr") || language.hasPrefix("az")
}

/// Enumerate only the requested slice, preserving its UTF-16 offsets in the receiver.
private func lines(of units: [UInt16], in range: Range<Int>, paragraphs: Bool)
    -> [(contents: Range<Int>, enclosing: Range<Int>)] {
    let text = String(decoding: units[range], as: UTF16.self)
    var result: [(Range<Int>, Range<Int>)] = []
    var index = text.startIndex
    var offset = range.lowerBound
    while index < text.endIndex {
        let position = index..<index
        let block = paragraphs ? text._paragraphBounds(around: position) : text._lineBounds(around: position)
        let contentsEnd = offset + text.utf16.distance(from: index, to: block.contentsEnd)
        let end = contentsEnd + text.utf16.distance(from: block.contentsEnd, to: block.end)
        result.append((offset..<contentsEnd, offset..<end))
        index = block.end
        offset = end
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

/// The matches of the ICU regular expression inside the range: the first with `first`, else
/// every one; `anchored` keeps only matches that follow on from the start of the range.
/// A pattern ICU does not compile matches nowhere.
private func expressionMatches(_ pattern: [UInt16], in units: [UInt16], range: Range<Int>, _ options: String.CompareOptions,
                               first: Bool) -> [[Range<Int>?]] {
    guard let expression = ICU.Expression(pattern, caseInsensitive: options.contains(.caseInsensitive)) else {
        return []
    }
    return expression.matches(in: units, range: range, anchored: options.contains(.anchored), first: first)
}

/// A group reference has at most as many digits as the largest group number.
/// A missing group expands to empty (String memo X15).
private func expandTemplate(_ template: [UInt16], match: [Range<Int>?], in units: [UInt16]) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    let dollar = UInt16(UInt8(ascii: "$")), backslash = UInt16(UInt8(ascii: "\\"))
    let digits = String(match.count - 1).utf8.count
    func digit(_ at: Int) -> Int? {
        at < template.count && template[at] >= 0x30 && template[at] <= 0x39 ? Int(template[at] - 0x30) : nil
    }
    while index < template.count {
        let unit = template[index]
        if unit == backslash {
            index += 1
            if index < template.count {
                result.append(template[index])
                index += 1
            }
        } else if unit == dollar, let firstDigit = digit(index + 1) {
            var group = firstDigit
            var next = index + 2
            while next - index <= digits, let more = digit(next) {
                group = group * 10 + more
                next += 1
            }
            if group < match.count, let groupRange = match[group] {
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

private func encodeSingleByteString(_ string: String, using encoding: String.Encoding, lossy: Bool) -> Data? {
    func encode(_ text: String, substituting: Bool) -> Data? {
        if encoding == .windowsCP1252 {
            return ICUStringEncoding.windows1252.encode(Array(text.utf16), lossy: substituting).map { Data($0) }
        }
        var bytes = Data()
        for scalar in text.unicodeScalars {
            let byte: UInt8?
            switch encoding {
            case .ascii: byte = scalar.isASCII ? UInt8(scalar.value) : nil
            case .isoLatin1: byte = UInt8(exactly: scalar.value)
            default: byte = UInt8(macRomanFor: scalar)
            }
            if let byte {
                bytes.append(byte)
            } else if substituting {
                for _ in scalar.utf16 {
                    bytes.append(UInt8(ascii: "?"))
                }
            } else {
                return nil
            }
        }
        return bytes
    }

    return encode(string, substituting: false)
        ?? encode(String(decoding: ICU.normalize(string.nashiUnits[...], .nfc), as: UTF16.self), substituting: lossy)
}

/// Uses the shared string conversions, ICU legacy converters, and
/// swift-foundation’s non-lossy ASCII handling.
enum StringConversion {
    case standard(StringEncoding)
    case legacy(ICUStringEncoding)
    case nonLossyASCII

    init(_ encoding: String.Encoding, for api: String) {
        switch encoding {
        case .windowsCP1252: self = .legacy(.windows1252)
        case .shiftJIS: self = .legacy(.shiftJIS)
        case .japaneseEUC: self = .legacy(.japaneseEUC)
        case .nonLossyASCII: self = .nonLossyASCII
        case .ascii, .utf8, .isoLatin1, .macOSRoman, .utf16, .utf16BigEndian, .utf16LittleEndian, .utf32, .utf32BigEndian, .utf32LittleEndian:
            self = .standard(StringEncoding(encoding.rawValue, for: api))
        default:
            nashiUnimplemented(api)
        }
    }

    func encode(_ units: [UInt16], lossy: Bool, external: Bool) -> [UInt8]? {
        switch self {
        case .standard(let encoding):
            return encodeText(units, encoding, lossy: lossy, external: external)
        case .legacy(let encoding):
            return encoding.encode(units, lossy: lossy)
        case .nonLossyASCII:
            return String(decoding: units, as: UTF16.self)
                .data(using: .nonLossyASCII, allowLossyConversion: lossy).map { Array($0) }
        }
    }

    func decode(_ bytes: UnsafeRawBufferPointer) -> [UInt16]? {
        switch self {
        case .standard(let encoding):
            return decodeText(bytes, encoding)
        case .legacy(let encoding):
            return encoding.decode(bytes)
        case .nonLossyASCII:
            return String(bytes: bytes, encoding: .nonLossyASCII).map { Array($0.utf16) }
        }
    }
}

/// swift-foundation sends the conversions it has no code for to this function, which
/// swift-corelibs-foundation replaces on Linux; the target's Foundation replaces it so.
@_dynamicReplacement(for: _cfStringEncodingConvert(string:using:allowLossyConversion:))
func nashiStringEncodingConvert(string: String, using encoding: UInt, allowLossyConversion: Bool) -> Data? {
    let encoding = String.Encoding(rawValue: encoding)
    switch encoding {
    case .ascii, .isoLatin1, .macOSRoman, .windowsCP1252:
        return encodeSingleByteString(string, using: encoding, lossy: allowLossyConversion)
    default:
        break
    }
    let conversion = StringConversion(encoding, for: "StringProtocol.data(using:allowLossyConversion:)")
    return conversion.encode(Array(string.utf16), lossy: allowLossyConversion, external: true).map { Data($0) }
}

@_dynamicReplacement(for: _cfMakeStringFromBytes(_:encoding:))
func nashiMakeStringFromBytes(_ bytes: UnsafeBufferPointer<UInt8>, encoding: UInt) -> String? {
    let conversion = StringConversion(String.Encoding(rawValue: encoding), for: "String.init(bytes:encoding:)")
    return conversion.decode(UnsafeRawBufferPointer(bytes)).map { String(decoding: $0, as: UTF16.self) }
}


// The vendored Japanese EUC cases call these hooks. The pinned sources declare
// them in FoundationEssentials without providing replacements on this target.
@_dynamicReplacement(for: _icuStringEncodingConvert(string:using:allowLossyConversion:))
func nashiICUStringEncodingConvert(string: String, using encoding: String.Encoding, allowLossyConversion: Bool) -> Data? {
    nashiStringEncodingConvert(string: string, using: encoding.rawValue, allowLossyConversion: allowLossyConversion)
}

@_dynamicReplacement(for: _icuMakeStringFromBytes(_:encoding:))
func nashiICUMakeStringFromBytes(_ bytes: UnsafeBufferPointer<UInt8>, encoding: String.Encoding) -> String? {
    nashiMakeStringFromBytes(bytes, encoding: encoding.rawValue)
}
