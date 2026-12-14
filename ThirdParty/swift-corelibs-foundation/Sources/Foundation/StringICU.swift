// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE,
// `Sources/CoreFoundation/CFStringTransform.c`, `Sources/CoreFoundation/CFStringUtilities.c`
// and `Sources/CoreFoundation/CFString.c`. Changed by Nashi to call the toolchain's
// _FoundationICU from Swift over UTF-16 buffers for transforms, comparison, boundaries,
// regular expressions and normalization.

internal import _FoundationICU
import FoundationInternationalization

enum ICU {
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

    // MARK: Transliteration (CFStringTransform in CFStringTransform.c)

    /// The registry of transliterators, filled at the first use. The first opening of a
    /// reverse transliterator in a process fails in ICU unless the registry is filled before it.
    private static let registry: Int32 = swift_utrans_countAvailableIDs()

    /// The text after the ICU transliterator `identifier` ran over it in the direction asked
    /// for, or nil where ICU has no such transliterator.
    static func transliterate(_ units: [UInt16], identifier: [UInt16], reverse: Bool) -> [UInt16]? {
        _ = registry
        var status = U_ZERO_ERROR
        guard let transliterator = swift_utrans_openU(identifier, Int32(identifier.count), reverse ? UTRANS_REVERSE : UTRANS_FORWARD, nil, 0, nil, &status),
              succeeded(status) else {
            return nil
        }
        defer { swift_utrans_close(transliterator) }
        var capacity = max(16, units.count * 4)
        while true {
            var status = U_ZERO_ERROR
            var buffer = units + [UInt16](repeating: 0, count: capacity - units.count)
            var length = Int32(units.count)
            var limit = Int32(units.count)
            buffer.withUnsafeMutableBufferPointer {
                swift_utrans_transUChars(transliterator, $0.baseAddress!, &length, Int32(capacity), 0, &limit, &status)
            }
            if status == U_BUFFER_OVERFLOW_ERROR {
                capacity = max(Int(length), capacity * 2)
                continue
            }
            guard succeeded(status) else {
                return nil
            }
            return Array(buffer.prefix(Int(length)))
        }
    }

    // MARK: Boundaries

    enum BreakKind {
        case word, sentence
    }

    /// The pieces ICU's break iterator of the kind cuts the text into, each with whether it is
    /// a word (the rule status of its end is not that of a run without letters, digits or
    /// ideographs); for sentences every piece counts.
    static func pieces(of units: [UInt16], _ kind: BreakKind, locale: String) -> [(range: Range<Int>, isWord: Bool)] {
        guard !units.isEmpty else {
            return []
        }
        var status = U_ZERO_ERROR
        let type = kind == .word ? UBRK_WORD : UBRK_SENTENCE
        guard let iterator = units.withUnsafeBufferPointer({ swift_ubrk_open(type, locale, $0.baseAddress, Int32(units.count), &status) }),
              succeeded(status) else {
            return []
        }
        defer { swift_ubrk_close(iterator) }
        var result: [(Range<Int>, Bool)] = []
        var start = swift_ubrk_first(iterator)
        while true {
            let end = swift_ubrk_next(iterator)
            guard end != UBRK_DONE else {
                break
            }
            let isWord = kind == .sentence || swift_ubrk_getRuleStatus(iterator) >= UBRK_WORD_NONE_LIMIT.rawValue
            result.append((Int(start)..<Int(end), isWord))
            start = end
        }
        // The text must stay alive while the iterator reads it.
        withExtendedLifetime(units) {}
        return result
    }

    // MARK: Collation (_CFCompareStringsWithLocale and __CompareTextDefault in CFStringUtilities.c)

    /// The collator Core Foundation compares with for the locale identifier: no normalization,
    /// punctuation not ignorable, primary strength, no case level, no numeric ordering.
    final class Collator {
        let collator: OpaquePointer

        init?(locale: String) {
            var status = U_ZERO_ERROR
            guard let collator = swift_ucol_open(locale, &status), succeeded(status) else {
                return nil
            }
            self.collator = collator
            set(UCOL_NORMALIZATION_MODE, UCOL_OFF)
            set(UCOL_ALTERNATE_HANDLING, UCOL_NON_IGNORABLE)
            set(UCOL_STRENGTH, UCOL_PRIMARY)
            set(UCOL_CASE_LEVEL, UCOL_OFF)
            set(UCOL_NUMERIC_COLLATION, UCOL_OFF)
        }

        deinit {
            swift_ucol_close(collator)
        }

        private func set(_ attribute: UColAttribute, _ value: UColAttributeValue) {
            var status = U_ZERO_ERROR
            swift_ucol_setAttribute(collator, attribute, value, &status)
        }

        private func order(_ text1: ArraySlice<UInt16>, _ text2: ArraySlice<UInt16>) -> Int {
            let result = text1.withUnsafeBufferPointer { one in
                text2.withUnsafeBufferPointer { two in
                    swift_ucol_strcoll(collator, one.baseAddress, Int32(one.count), two.baseAddress, Int32(two.count))
                }
            }
            return result == UCOL_LESS ? -1 : result == UCOL_GREATER ? 1 : 0
        }

        /// The order of the two texts as __CompareTextDefault finds it: a primary difference
        /// first, then one of the strength and case level the options leave, then (where the
        /// options are literal) the differences of width and composition, and last a tertiary
        /// difference or one of code points. `equivalent` is whether no difference was found
        /// before the last two steps.
        func compare(_ text1: ArraySlice<UInt16>, _ text2: ArraySlice<UInt16>, _ flags: ComparisonFlags) -> (order: Int, equivalent: Bool) {
            if flags.numeric {
                set(UCOL_NUMERIC_COLLATION, UCOL_ON)
            }
            defer {
                set(UCOL_NORMALIZATION_MODE, UCOL_OFF)
                set(UCOL_STRENGTH, UCOL_PRIMARY)
                set(UCOL_CASE_LEVEL, UCOL_OFF)
                set(UCOL_NUMERIC_COLLATION, UCOL_OFF)
            }
            var result = order(text1, text2) * 2
            if result == 0 {
                set(UCOL_NORMALIZATION_MODE, UCOL_ON)
                set(UCOL_STRENGTH, flags.diacriticInsensitive ? UCOL_PRIMARY : UCOL_SECONDARY)
                set(UCOL_CASE_LEVEL, flags.caseInsensitive ? UCOL_OFF : UCOL_ON)
                result = order(text1, text2)
            }
            if result == 0 && !flags.nonliteral {
                result = specials(text1, text2, flags)
            }
            let equivalent = result == 0
            if result == 0 {
                set(UCOL_NORMALIZATION_MODE, UCOL_ON)
                set(UCOL_STRENGTH, UCOL_TERTIARY)
                set(UCOL_CASE_LEVEL, UCOL_ON)
                result = order(text1, text2)
                if result == 0 {
                    result = text1.lexicographicallyPrecedes(text2) ? -1 : text2.lexicographicallyPrecedes(text1) ? 1 : 0
                }
            }
            return (result, equivalent)
        }

        /// __CompareSpecials: with the case of each collation element folded, the first
        /// difference of width or circling, else the first element of a mark that one text
        /// spells with more code units than the other (the longer sorts first).
        private func specials(_ text1: ArraySlice<UInt16>, _ text2: ArraySlice<UInt16>, _ flags: ComparisonFlags) -> Int {
            let upperMin: Int32 = 0x80 | 0x0F, upperMax: Int32 = 0x80 | 0x17, upperToLower: Int32 = 0x80 | 0x0A
            var orderWidth = 0, orderComposition = 0
            var status = U_ZERO_ERROR
            let copy1 = Array(text1), copy2 = Array(text2)
            let elements1 = swift_ucol_openElements(collator, copy1, Int32(copy1.count), &status)
            let elements2 = swift_ucol_openElements(collator, copy2, Int32(copy2.count), &status)
            defer {
                swift_ucol_closeElements(elements1)
                swift_ucol_closeElements(elements2)
                withExtendedLifetime((copy1, copy2)) {}
            }
            guard succeeded(status) else {
                return 0
            }
            var start1: Int32 = 0, start2: Int32 = 0
            while true {
                let order1 = swift_ucol_next(elements1, &status), order2 = swift_ucol_next(elements2, &status)
                guard succeeded(status), order1 != UCOL_NULLORDER, order2 != UCOL_NULLORDER else {
                    break
                }
                let offset1 = swift_ucol_getOffset(elements1), offset2 = swift_ucol_getOffset(elements2)
                if order1 & ~0xFF == order2 & ~0xFF {
                    if order1 & ~0xFFFF != 0 {
                        var tertiary1 = order1 & 0xFF, tertiary2 = order2 & 0xFF
                        if tertiary1 >= upperMin && tertiary1 <= upperMax {
                            tertiary1 -= upperToLower
                        }
                        if tertiary2 >= upperMin && tertiary2 <= upperMax {
                            tertiary2 -= upperToLower
                        }
                        if tertiary1 != tertiary2 {
                            orderWidth = tertiary1 < tertiary2 ? -1 : 1
                            break
                        }
                    } else if order1 & 0xFF00 != 0, orderComposition == 0, !flags.nonliteral {
                        let length1 = offset1 - start1, length2 = offset2 - start2
                        if length1 != length2 {
                            orderComposition = length1 > length2 ? -1 : 1
                        }
                    }
                }
                start1 = offset1
                start2 = offset2
            }
            return orderWidth != 0 ? orderWidth : orderComposition
        }
    }

    // MARK: Regular expressions

    final class Expression {
        let expression: OpaquePointer
        private var text: [UInt16] = []

        /// nil where the pattern is not one ICU compiles.
        init?(_ pattern: [UInt16], caseInsensitive: Bool) {
            var status = U_ZERO_ERROR
            var error = UParseError()
            guard let expression = swift_uregex_open(pattern, Int32(pattern.count), caseInsensitive ? UREGEX_CASE_INSENSITIVE.rawValue : 0, &error, &status),
                  succeeded(status) else {
                return nil
            }
            self.expression = expression
        }

        deinit {
            swift_uregex_close(expression)
        }

        /// The matches inside `range` of the text, each as the ranges of the whole match and
        /// of its groups (nil for a group that took no part). With `anchored` each match must
        /// begin where the one before it ended, the first at the start of the range; with
        /// `first` only one match is taken.
        func matches(in units: [UInt16], range: Range<Int>, anchored: Bool, first: Bool) -> [[Range<Int>?]] {
            text = units
            var status = U_ZERO_ERROR
            text.withUnsafeBufferPointer { swift_uregex_setText(expression, $0.baseAddress, Int32($0.count), &status) }
            swift_uregex_setRegion(expression, Int32(range.lowerBound), Int32(range.upperBound), &status)
            guard succeeded(status) else {
                return []
            }
            let groups = Int(swift_uregex_groupCount(expression, &status))
            var found: [[Range<Int>?]] = []
            var expected = range.lowerBound
            while swift_uregex_findNext(expression, &status) != 0, succeeded(status) {
                var match: [Range<Int>?] = []
                for group in 0...groups {
                    let start = Int(swift_uregex_start(expression, Int32(group), &status)), end = Int(swift_uregex_end(expression, Int32(group), &status))
                    match.append(start < 0 ? nil : start..<end)
                }
                guard let whole = match[0], !anchored || whole.lowerBound == expected else {
                    break
                }
                found.append(match)
                expected = whole.upperBound
                if first {
                    break
                }
            }
            return found
        }
    }

    // MARK: Normalization

    enum Form {
        case nfc, nfkd, nfkc
    }

    static func normalizer(_ form: Form) -> OpaquePointer? {
        var status = U_ZERO_ERROR
        switch form {
        case .nfc: return swift_unorm2_getNFCInstance(&status)
        case .nfkd: return swift_unorm2_getNFKDInstance(&status)
        case .nfkc: return swift_unorm2_getNFKCInstance(&status)
        }
    }

    static func normalize(_ units: ArraySlice<UInt16>, _ form: Form) -> [UInt16] {
        guard !units.isEmpty, let normalizer = normalizer(form) else {
            return Array(units)
        }
        let source = Array(units)
        return filled { buffer, capacity, status in
            swift_unorm2_normalize(normalizer, source, Int32(source.count), buffer, capacity, &status)
        } ?? source
    }

    /// CFStringNormalize joins trailing jamo only to a syllable formed from leading jamo
    /// in the input (String memo E16 and the CFString.c Hangul composition path).
    static func normalizeCanonicalSegments(_ units: [UInt16]) -> [UInt16] {
        var result: [UInt16] = []
        var start = 0
        var index = 0
        var previous: UInt32 = 0
        while index < units.count {
            let current = scalar(in: units, at: index)
            // ICU composes a preformed Hangul syllable only when it is LV and followed by T.
            if (0xAC00...0xD7A3).contains(previous), composed(previous, current.value) != nil {
                result += normalize(units[start..<index], .nfc)
                start = index
            }
            previous = current.value
            index += current.count
        }
        if start == 0 { return normalize(units[...], .nfc) }
        result += normalize(units[start...], .nfc)
        return result
    }

    /// CFStringNormalize composes compatibility results within canonical segments.
    /// Ask ICU for the canonical boundaries and use its NFKC mappings within each.
    static func normalizeCompatibilitySegments(_ units: [UInt16]) -> [UInt16] {
        guard let canonical = normalizer(.nfc) else { return normalize(units[...], .nfkc) }
        var start = 0
        var index = 0
        var result: [UInt16] = []
        while index < units.count {
            let current = scalar(in: units, at: index)
            if index > start, swift_unorm2_hasBoundaryBefore(canonical, UChar32(bitPattern: current.value)) != 0 {
                result += normalize(units[start..<index], .nfkc)
                start = index
            }
            index += current.count
        }
        result += normalize(units[start...], .nfkc)
        return result
    }

    /// The character that canonically composes of the two, or nil.
    static func composed(_ first: UInt32, _ second: UInt32) -> UInt32? {
        guard let normalizer = normalizer(.nfc) else {
            return nil
        }
        let result = swift_unorm2_composePair(normalizer, UChar32(bitPattern: first), UChar32(bitPattern: second))
        return result < 0 ? nil : UInt32(result)
    }
}
