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
// stdlib/public/Darwin/Foundation/NSStringAPI.swift). The constants, padding and normalization
// are in CFStringMembers.swift and StringNormalization.swift, the URL operations in
// StringPercentEncoding.swift.

@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime
internal import Synchronization

private struct StringSearchPattern: Hashable {
    let text: String
    let ignoresCase: Bool

    // String equality reuses a compiled pattern across equivalent scalar spellings (String.md).
    private static let compiled = Mutex<[Self: Regex<AnyRegexOutput>]>([:])

    func expression() -> Regex<AnyRegexOutput>? {
        Self.compiled.withLock { expressions in
            if let existing = expressions[self] { return existing }
            guard let regex = try? Regex(text) else { return nil }
            let configured = regex.wordBoundaryKind(.simple).ignoresCase(ignoresCase)
            expressions[self] = configured
            return configured
        }
    }
}

extension NSString {
    @frozen
    public struct EnumerationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }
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
        var range = nashiNSRange(aRange)
        guard range.length > 0 else { return nil }
        let units = utf16
        let end = nashiIndex(range.location + range.length)
        if end != units.endIndex, isLowSurrogate(UInt32(units[end])),
           isHighSurrogate(UInt32(units[units.index(before: end)])) {
            range.length -= 1
        }
        var splitStart: Int?
        var splitStarter: Int?
        if range.location > 0 {
            let start = nashiIndex(range.location)
            if isLowSurrogate(UInt32(units[start])),
               isHighSurrogate(UInt32(units[units.index(before: start)])) {
                // A bound inside a following grapheme leaves the initial low surrogate
                // alone for membership, but a match still starts at the scalar boundary.
                let base = Substring(self).base
                let pairEnd = units.index(after: start)
                let scalarEnd = end.samePosition(in: base.unicodeScalars) ?? base.utf16.index(after: end)
                if !aSet.usesSupplementaryScalarSearch,
                   pairEnd.samePosition(in: base) != nil, end > pairEnd,
                   scalarEnd.samePosition(in: base.unicodeScalars) != nil {
                    var starter = base.unicodeScalars.index(before: scalarEnd)
                    while starter > pairEnd, starter.samePosition(in: base) == nil {
                        base.unicodeScalars.formIndex(before: &starter)
                    }
                    let graphemeEnd = base.index(after: starter)
                    let afterStarter = base.unicodeScalars.index(after: starter)
                    if afterStarter < graphemeEnd, end < graphemeEnd,
                       base.unicodeScalars[afterStarter..<graphemeEnd]
                           .allSatisfy({ isMark($0.value) || $0.value == 0x200D
                               || $0.properties.isEmojiModifier || $0.properties.isEmoji }) {
                        splitStart = range.location
                        splitStarter = nashiOffset(starter)
                    }
                }
                if splitStart == nil {
                    range.location -= 1
                    range.length += 1
                }
            }
        }
        let found = nashiObject.rangeOfCharacter(from: aSet, options: mask, range: range, splitStarter: splitStarter)
        if let splitStart, found.location == splitStart {
            return nashiIndexes((splitStart - 1)..<(splitStart + found.length))
        }
        return nashiIndexes(found)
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
        if case .nonLossyASCII = conversion {
            return nonLossyASCIILength()
        }
        return conversion.encode(nashiUnits, lossy: false, external: false)?.count ?? 0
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
    /// class finds it, with the same locale casing as folding; with
    /// `regularExpression` prefers Swift Regex without a locale (String memo Y18).
    public func range<T>(of aString: T, options mask: String.CompareOptions = [], range searchRange: Range<Self.Index>? = nil,
                         locale: Locale? = nil) -> Range<Self.Index>? where T: StringProtocol {
        let units = nashiUnits, wanted = Array(aString.utf16)
        let range = searchRange.map(nashiOffsets) ?? 0..<units.count
        if mask.contains(.regularExpression) {
            // Regex search uses only anchoring and case insensitivity (String memo Y18).
            if locale == nil, let expression = StringSearchPattern(
                text: String(aString), ignoresCase: mask.contains(.caseInsensitive)
            ).expression() {
                let text = Substring(self)[nashiIndexes(range)]
                if mask.contains(.anchored) {
                    return text.prefixMatch(of: expression)?.range
                }
                return text.firstMatch(of: expression)?.range
            }
            // ICU can compile lookbehind and search the range with context from the receiver.
            var end = range.upperBound
            if !range.isEmpty, end < units.count, isHighSurrogate(UInt32(units[end - 1])),
               isLowSurrogate(UInt32(units[end])) {
                end += 1
            }
            let matches = expressionMatches(wanted, in: units, range: range.lowerBound..<end, mask, first: true)
            guard let match = matches.first, let bounds = match[0] else { return nil }
            return nashiIndexes(bounds)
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
            // Regex replacement uses only anchoring and case insensitivity (String memo X24).
            var end = range.upperBound
            if !range.isEmpty, end < units.count, isHighSurrogate(UInt32(units[end - 1])),
               isLowSurrogate(UInt32(units[end])) {
                end += 1
            }
            for match in expressionMatches(wanted, in: units, range: range.lowerBound..<end, options, first: false) {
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

/// Turkic casing follows the language code prefix, including in three-letter codes
/// (docs/spec/Foundation/String.md, E18).
private func isTurkic(_ locale: Locale) -> Bool {
    guard let language = locale.language.languageCode?.identifier else {
        return false
    }
    return language.hasPrefix("tr") || language.hasPrefix("az")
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

/// The encodings of String.Encoding that the members of this file convert to: those of the
/// string class, Windows Latin 1 (CFStringMembers.swift), Shift JIS and Japanese EUC (the oracle's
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
            case .latin1:
                return latinBytes(units, lossy: lossy) { UInt8(exactly: $0) }
            case .macRoman:
                return latinBytes(units, lossy: lossy) { $0 < 0x80 ? UInt8($0) : macOSRomanBytes[$0] }
            default:
                return encodeText(units, encoding, lossy: lossy, external: external)
            }
        case .windows1252:
            return latinBytes(units, lossy: lossy, encode: windows1252Byte)
        case .shiftJIS:
            return JapaneseTable.shiftJIS.encode(units, lossy: lossy)
        case .japaneseEUC:
            return JapaneseTable.japaneseEUC.encode(units, lossy: lossy)
        case .nonLossyASCII:
            return encodeNonLossyASCII(units)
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

/// Encodes each UTF-16 code unit. Supplementary scalars use two Unicode escapes.
private func encodeNonLossyASCII(_ units: [UInt16]) -> [UInt8] {
    var bytes: [UInt8] = []
    bytes.reserveCapacity(units.count)
    for unit in units {
        switch unit {
        case 0x5C:
            bytes.append(contentsOf: [0x5C, 0x5C])
        case 0x20...0x7E, 0x09, 0x0A, 0x0D:
            bytes.append(UInt8(unit))
        case 0...0xFF:
            bytes.append(0x5C)
            for shift in [6, 3, 0] {
                bytes.append(0x30 + UInt8((unit >> shift) & 7))
            }
        default:
            bytes.append(contentsOf: [0x5C, 0x75])
            for shift in [12, 8, 4, 0] {
                let digit = UInt8((unit >> shift) & 15)
                bytes.append(digit < 10 ? 0x30 + digit : 0x61 + digit - 10)
            }
        }
    }
    return bytes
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
