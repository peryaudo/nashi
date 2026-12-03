// SPDX-License-Identifier: Apache-2.0
// The range of the composed character sequence at an index of UTF-16 text
// (https://developer.apple.com/documentation/foundation/nsstring/rangeofcomposedcharactersequence(at:)).
// What belongs to one sequence follows CFStringGetRangeOfCharacterClusterAtIndex and
// _CFStringInlineBufferGetComposedRange in Sources/CoreFoundation/CFString.c of
// swiftlang/swift-corelibs-foundation: marks after a base, the jamo of one Hangul syllable,
// letters joined by a virama, pairs of regional indicators, and emoji joined into one
// pictograph, for which the standard library's grapheme breaking is asked. The oracle's
// answers are in docs/spec/Foundation/NSString.md (O-Q).
// Parts of this file are adapted from those functions of swift-corelibs-foundation,
// Copyright Apple Inc. and the Swift project authors, Apache License v2.0 with Runtime
// Library Exception; the record is in THIRD_PARTY_NOTICES.md.

private func category(_ scalar: UInt32) -> Unicode.GeneralCategory? {
    Unicode.Scalar(scalar)?.properties.generalCategory
}

/// A character of one of the mark categories.
func isMark(_ scalar: UInt32) -> Bool {
    guard scalar >= 0x300, let category = category(scalar) else {
        return false
    }
    return category == .nonspacingMark || category == .spacingMark || category == .enclosingMark
}

/// A character of one of the letter or mark categories.
func isLetterOrMark(_ scalar: UInt32) -> Bool {
    guard let category = category(scalar) else {
        return false
    }
    switch category {
    case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter, .nonspacingMark, .spacingMark, .enclosingMark:
        return true
    default:
        return false
    }
}

private func isVirama(_ scalar: UInt32) -> Bool {
    scalar == 0x034F || combiningClass(scalar) == 9
}

private func isRegionalIndicator(_ text: StringUnits, _ index: Int) -> Bool {
    text.at(index) == 0xD83C && text.at(index + 1) >= 0xDDE6 && text.at(index + 1) <= 0xDDFF
}

private enum HangulState {
    case leading, vowel, trailing, syllable, closedSyllable, none
}

private func isClosedSyllable(_ scalar: UInt32) -> Bool {
    (scalar - 0xAC00) % 28 != 0
}

private func isJamo(_ scalar: UInt32) -> Bool { scalar >= 0x1100 && scalar <= 0x11F9 }
private func isSyllable(_ scalar: UInt32) -> Bool { scalar >= 0xAC00 && scalar <= 0xD7AF }

/// The base at `index` with what combines with it on both sides.
private func baseRange(of text: StringUnits, at index: Int, grapheme: Bool) -> Range<Int> {
    func extends(_ scalar: UInt32, afterStart: Bool) -> Bool {
        (afterStart && scalar >= 0x1F3FB && scalar <= 0x1F3FF) || (grapheme ? isGraphemeExtend(scalar) : isMark(scalar) || scalar == 0x200D)
            || (scalar >= 0xE0020 && scalar <= 0xE007F) || scalar == 0xFF9E || scalar == 0xFF9F || (scalar & 0x1FFFF0) == 0xF870
    }
    var start = index, end = index + 1
    var character = text.at(start)
    if isHighSurrogate(character) && isLowSurrogate(text.at(start + 1)) {
        end += 1
        character = scalarOfPair(character, text.at(start + 1))
    }
    while start > 0 {
        if character < 0x10000 && isLowSurrogate(character) && isHighSurrogate(text.at(start - 1)) {
            character = scalarOfPair(text.at(start - 1), character)
            start -= 1
            if start == 0 {
                break
            }
        }
        guard extends(character, afterStart: start > 0) else {
            break
        }
        start -= 1
        character = text.at(start)
    }
    if isJamo(character) || isSyllable(character) {
        let initial: HangulState = character < 0x1160 ? .leading : character < 0x11A8 ? .vowel : character < 0xAC00 ? .trailing
            : isClosedSyllable(character) ? .closedSyllable : .syllable
        var state = initial
        while true {
            let before = text.at(start - 1)
            guard isJamo(before) || isSyllable(before) else {
                break
            }
            switch state {
            case .vowel:
                if before <= 0x115F {
                    state = .leading
                } else if isSyllable(before) && !isClosedSyllable(before) {
                    state = .syllable
                } else if before > 0x11A2 {
                    state = .none
                }
            case .trailing:
                if before >= 0x1160 && before <= 0x11A2 {
                    state = .vowel
                } else if isSyllable(before) {
                    state = isClosedSyllable(before) ? .closedSyllable : .syllable
                } else if before < 0x1160 {
                    state = .none
                }
            default:
                state = before < 0x1160 ? .leading : .none
            }
            if state == .none {
                break
            }
            start -= 1
        }
        state = initial
        while true {
            let after = text.at(end)
            guard after > 0, isJamo(after) || isSyllable(after) else {
                break
            }
            switch state {
            case .syllable, .vowel:
                state = after >= 0x1160 && after <= 0x11F9 ? (after < 0x11A8 ? .vowel : .trailing) : .none
            case .closedSyllable, .trailing:
                state = after >= 0x11A8 && after <= 0x11F9 ? .trailing : .none
            default:
                state = after < 0x1160 ? .leading : after < 0x11A8 ? .vowel : after >= 0xAC00 ? (isClosedSyllable(after) ? .closedSyllable : .syllable) : .none
            }
            if state == .none {
                break
            }
            end += 1
        }
    }
    while true {
        var after = text.at(end)
        guard after > 0 else {
            break
        }
        var step = 1
        if isHighSurrogate(after) && isLowSurrogate(text.at(end + 1)) {
            after = scalarOfPair(after, text.at(end + 1))
            step = 2
        }
        guard extends(after, afterStart: true) else {
            break
        }
        end += step
    }
    return start..<end
}

/// Whether U+200D joins two of this character into one grapheme that a letter before them is
/// no part of, which holds for the characters that make pictographs.
private func isPictographic(_ scalar: Unicode.Scalar) -> Bool {
    guard scalar.value >= 0xA9 else {
        return false
    }
    var joined = String.UnicodeScalarView()
    joined.append("a")
    joined.append(scalar)
    joined.append("\u{200D}")
    joined.append(scalar)
    return String(joined).count == 2
}

/// The grapheme that holds the code unit at `index`, where it holds a pictograph.
private func pictographRange(of text: StringUnits, at index: Int) -> Range<Int>? {
    var low = index, high = index
    let window = 64
    while low > 0 && index - low < window {
        low -= 1
    }
    while high < text.count && high - index < window {
        high += 1
    }
    let string = String(decoding: text.units[(text.start + low)..<(text.start + high)], as: UTF16.self)
    var offset = low
    for character in string {
        let length = character.utf16.count
        if index < offset + length {
            guard offset > low || low == 0, offset + length < high || high == text.count else {
                return nil
            }
            return character.unicodeScalars.contains(where: isPictographic) ? offset..<(offset + length) : nil
        }
        offset += length
    }
    return nil
}

/// The range of the character cluster that holds the code unit at `index`, which lies inside
/// the text. `grapheme` asks for the cluster a search respects; otherwise the composed
/// character sequence.
func composedRange(of text: StringUnits, at index: Int, grapheme: Bool) -> Range<Int> {
    let length = text.count
    var range = baseRange(of: text, at: index, grapheme: grapheme)
    var character = text.at(range.lowerBound)
    if range.count > 1 && isHighSurrogate(character) && isLowSurrogate(text.at(range.lowerBound + 1)) {
        character = scalarOfPair(character, text.at(range.lowerBound + 1))
    }
    if character == 0x200D || isLetterOrMark(character) {
        var location = range.lowerBound
        var current = location
        while current > 1 {
            current -= 1
            var before = text.at(current)
            var joins = isVirama(before)
            if !joins && before == 0x200D {
                current -= 1
                joins = isVirama(text.at(current))
            }
            guard joins && current > 0 else {
                break
            }
            current -= 1
            current = baseRange(of: text, at: current, grapheme: grapheme).lowerBound
            before = text.at(current)
            if isLowSurrogate(before) && isHighSurrogate(text.at(current - 1)) {
                before = scalarOfPair(text.at(current - 1), before)
                current -= 1
            }
            guard isLetterOrMark(before) else {
                break
            }
            location = current
        }
        range = location..<range.upperBound
        if range.count > 1 && range.upperBound < length {
            var end = range.upperBound
            while true {
                let last = text.at(end - 1)
                guard last == 0x200D || isVirama(last) else {
                    break
                }
                var next = text.at(end)
                if next == 0x200D {
                    end += 1
                    next = text.at(end)
                }
                if isHighSurrogate(next) && isLowSurrogate(text.at(end + 1)) {
                    next = scalarOfPair(next, text.at(end + 1))
                }
                guard isLetterOrMark(next) else {
                    break
                }
                end = baseRange(of: text, at: end, grapheme: grapheme).upperBound
                if end >= length {
                    break
                }
            }
            range = range.lowerBound..<end
        }
    }
    if range.count == 2 && isRegionalIndicator(text, range.lowerBound) {
        var first = range.lowerBound
        while first > 1 && isRegionalIndicator(text, first - 2) {
            first -= 2
        }
        if range.lowerBound > first && (range.lowerBound - first) % 4 != 0 {
            range = (range.lowerBound - 2)..<range.upperBound
        }
        if range.count == 2 && range.upperBound + 2 <= length && isRegionalIndicator(text, range.upperBound) {
            range = range.lowerBound..<(range.upperBound + 2)
        }
    }
    if let pictograph = pictographRange(of: text, at: range.lowerBound), pictograph.lowerBound <= range.lowerBound, range.upperBound <= pictograph.upperBound {
        range = pictograph
    }
    if range.lowerBound > 0 && range.count == 1 && text.at(range.lowerBound) == 0x200D {
        let before = baseRange(of: text, at: range.lowerBound - 1, grapheme: grapheme)
        if range.lowerBound == before.upperBound {
            range = before.lowerBound..<(before.upperBound + 1)
        }
    }
    if range.upperBound < length && text.at(range.upperBound) == 0x200D {
        range = range.lowerBound..<(range.upperBound + 1)
    }
    return range
}
