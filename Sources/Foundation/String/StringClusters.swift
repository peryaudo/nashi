// SPDX-License-Identifier: Apache-2.0
// What finding the range of a composed character sequence
// (https://developer.apple.com/documentation/foundation/nsstring/rangeofcomposedcharactersequence(at:))
// takes from Nashi: the categories of a character, and the emoji joined into one pictograph, for
// which the standard library's grapheme breaking is asked. The range itself is found in
// ThirdParty/swift-corelibs-foundation (CFStringClusters.swift).

private func category(_ scalar: UInt32) -> Unicode.GeneralCategory? {
    assignedScalar(scalar)?.properties.generalCategory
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
func pictographRange(of text: StringUnits, at index: Int) -> Range<Int>? {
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
