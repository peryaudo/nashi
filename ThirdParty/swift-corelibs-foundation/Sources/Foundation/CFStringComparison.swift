// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Comparing and searching UTF-16 text with options: what a cluster of
// characters is folded to, where a match may end, and how a comparison goes on after a difference
// that an option forgives. Adapted from swiftlang/swift-corelibs-foundation at the tag
// swift-6.4.3-RELEASE: `CFStringCompareWithOptionsAndLocale`, `CFStringFindWithOptionsAndLocale`
// and `__CFStringFoldCharacterClusterAtIndex` of `Sources/CoreFoundation/CFString.c`, and
// `CFUniCharPrioritySort` of `Sources/CoreFoundation/CFUnicodeDecomposition.c`. Changed by Nashi:
// written in Swift, with a callback for localized differences and no eight-bit fast path; the
// Turkic mappings follow CFUniCharMapCaseTo in `Sources/CoreFoundation/CFUniChar.c`. The
// properties of characters come from Nashi's StringComparison.swift and StringWidth.swift. The
// oracle's answers are in docs/spec/Foundation/NSString.md (O-C, O-F).

private let foldCapacity = 64

/// What the cluster of characters that begins at `index` with `character` is compared as under
/// the flags: the characters, and how many code units they stand for. No characters means the
/// cluster is compared as it is.
func foldCluster(_ first: UInt32, _ text: StringUnits, _ index: Int, _ flags: ComparisonFlags) -> (characters: [UInt32], used: Int) {
    var character = first
    guard character != 0 else {
        return ([], 0)
    }
    var out: [UInt32] = []
    var head = character
    var current = index + (character > 0xFFFF ? 2 : 1)
    if character < 0x80 && !(flags.turkic && character == 0x49) {
        if flags.caseInsensitive && character >= 0x41 && character <= 0x5A {
            character += 0x20
            out = [character]
        }
    } else {
        if flags.widthInsensitive && character >= 0xFF00 && character <= 0xFFEF {
            character = narrowForm(character)
            out = [character]
        }
        if character <= 0xFFFF && isHighSurrogate(character) && isLowSurrogate(text.at(current)) {
            character = scalarOfPair(character, text.at(current))
            current += 1
        }
        if flags.diacriticInsensitive || flags.nonliteral, let decomposed = canonicalDecomposition(character), decomposed.count <= foldCapacity {
            if flags.diacriticInsensitive && decomposed[0] < 0x0510 {
                character = decomposed[0]
                out = [character]
            } else if flags.nonliteral {
                character = decomposed[0]
                out = decomposed
            }
        }
        var turkicCapitalI = false
        if flags.caseInsensitive && flags.turkic && character == 0x49 {
            if out.count > 1 && out[1] == 0x307 {
                out.remove(at: 1)
                out[0] = 0x69
                character = 0x69
                turkicCapitalI = true
            } else if text.at(current) == 0x307 {
                out = [0x69]
                character = 0x69
                current += 1
                turkicCapitalI = true
            }
        }
        if flags.caseInsensitive && !turkicCapitalI, let folded = turkicFolding(character, flags) ?? caseFolding(character) {
            let dropMarks = flags.diacriticInsensitive && character < 0x0510
            let rest = out.dropFirst()
            out = folded.filter { !dropMarks || !isGraphemeExtend($0) }
            character = folded[folded.count - 1]
            out.append(contentsOf: rest)
        }
        head = character
    }
    if flags.diacriticInsensitive || flags.nonliteral {
        var fill = !(flags.diacriticInsensitive && character < 0x0510)
        var counted = out.count
        func next(at index: Int) -> (scalar: UInt32, step: Int) {
            let unit = text.at(index)
            if isHighSurrogate(unit) && isLowSurrogate(text.at(index + 1)) {
                return (scalarOfPair(unit, text.at(index + 1)), 2)
            }
            return (unit, 1)
        }
        if out.isEmpty {
            if fill {
                let (mark, step) = next(at: current)
                if isGraphemeExtend(mark) {
                    out = [character]
                    counted = 1
                    if !flags.diacriticInsensitive || mark > 0x050F {
                        out.append(contentsOf: canonicalDecomposition(mark) ?? [mark])
                        counted = out.count
                    }
                    current += step
                } else {
                    fill = false
                }
            }
        }
        while counted < foldCapacity {
            let (mark, step) = next(at: current)
            guard isGraphemeExtend(mark) else {
                break
            }
            if fill {
                out.append(contentsOf: canonicalDecomposition(mark) ?? [mark])
                counted = out.count
            } else if counted == 0 {
                out = [head]
                counted = 1
            }
            current += step
        }
        if out.count > 1 {
            var first = out.count - 1
            while first > 0 && isGraphemeExtend(out[first]) {
                first -= 1
            }
            if out.count - first > 1 {
                canonicallyOrder(&out, from: first)
            }
        }
    }
    return out.isEmpty ? ([], 0) : (out, current - index)
}

/// Orders the characters by their combining class after the leading ones of class zero,
/// keeping the order of characters of one class, as CFUniCharPrioritySort of
/// CFUnicodeDecomposition.c does: a character of class zero after a mark moves before it.
private func canonicallyOrder(_ characters: inout [UInt32], from first: Int) {
    var start = first
    while start < characters.count && combiningClass(characters[start]) == 0 {
        start += 1
    }
    guard characters.count - start > 1 else {
        return
    }
    let ranked = characters[start...].enumerated().sorted {
        let rank0 = combiningClass($0.element), rank1 = combiningClass($1.element)
        return rank0 != rank1 ? rank0 < rank1 : $0.offset < $1.offset
    }
    characters.replaceSubrange(start..., with: ranked.map { $0.element })
}

private func isASCIIDigit(_ unit: UInt32) -> Bool { unit >= 0x30 && unit <= 0x39 }
private func isASCIIUppercase(_ unit: UInt32) -> Bool { unit >= 0x41 && unit <= 0x5A }

/// An ASCII capital that folds to its small letter by adding 0x20 under the flags.
private func foldsByOffset(_ unit: UInt32, _ flags: ComparisonFlags) -> Bool {
    isASCIIUppercase(unit) && !(flags.turkic && unit == 0x49)
}

/// The case folding of the Turkic letters where the flags ask for it.
private func turkicFolding(_ scalar: UInt32, _ flags: ComparisonFlags) -> [UInt32]? {
    guard flags.turkic else {
        return nil
    }
    switch scalar {
    case 0x49: return [0x131]
    case 0x130: return [0x69]
    default: return nil
    }
}

/// -1, 0 or 1 as the first text is before, the same as, or after the second.
/// With `localized`, a difference between characters is decided by it instead, from the indexes
/// in the two texts where the difference was found (_CFCompareStringsWithLocale in CFString.c).
func compareText(_ text1: StringUnits, _ text2: StringUnits, _ flags: ComparisonFlags, localized: ((Int, Int) -> Int)? = nil) -> Int {
    let length1 = text1.count, length2 = text2.count
    let equalityOptions = flags.caseInsensitive || flags.nonliteral || flags.diacriticInsensitive || flags.widthInsensitive
    var index1 = 0, index2 = 0
    var buffer1: [UInt32] = [], buffer2: [UInt32] = []
    var position1 = 0, position2 = 0
    var used1 = 1, used2 = 1
    var result = 0
    // CFString.c advances the localized indexes only after a character
    // match drains both fold buffers. Equal digit runs bypass this step.
    var localizedIndexes = (0, 0)
    var forcedAt = (0, 0), numericEquivalence = false
    while index1 < length1 && index2 < length2 {
        var character1: UInt32, character2: UInt32
        if buffer1.isEmpty {
            character1 = text1.at(index1)
            if flags.caseInsensitive && foldsByOffset(character1, flags) && (!flags.forcedOrdering || result != 0) {
                character1 += 0x20
            }
            used1 = 1
        } else {
            character1 = buffer1[position1]
            position1 += 1
        }
        if buffer2.isEmpty {
            character2 = text2.at(index2)
            if flags.caseInsensitive && foldsByOffset(character2, flags) && (!flags.forcedOrdering || result != 0) {
                character2 += 0x20
            }
            used2 = 1
        } else {
            character2 = buffer2[position2]
            position2 += 1
        }
        if flags.numeric && buffer1.isEmpty && isASCIIDigit(character1) && buffer2.isEmpty && isASCIIDigit(character2) {
            var value1: UInt64 = 0, value2: UInt64 = 0
            let run1 = index1, run2 = index2
            repeat {
                value1 = value1 &* 10 &+ UInt64(character1 - 0x30)
                index1 += 1
                character1 = text1.at(index1)
            } while isASCIIDigit(character1)
            repeat {
                value2 = value2 &* 10 &+ UInt64(character2 - 0x30)
                index2 += 1
                character2 = text2.at(index2)
            } while isASCIIDigit(character2)
            if value1 == value2 {
                if flags.forcedOrdering && result == 0 && index1 - run1 != index2 - run2 {
                    result = index1 - run1 < index2 - run2 ? -1 : 1
                    numericEquivalence = true
                    forcedAt = (run1, run2)
                }
                continue
            }
            return value1 < value2 ? -1 : 1
        }
        if character1 != character2 {
            if !equalityOptions {
                return localized?(index1, index2) ?? (character1 < character2 ? -1 : 1)
            }
            if flags.forcedOrdering && result == 0 {
                result = character1 < character2 ? -1 : 1
                forcedAt = localizedIndexes
            }
            if character1 < 0x80 && character2 < 0x80 {
                if let localized {
                    // An ASCII mismatch uses the current source indexes even mid-fold.
                    return localized(index1, index2)
                }
                if !flags.caseInsensitive {
                    return character1 < character2 ? -1 : 1
                }
            }
            if isHighSurrogate(character1) && isLowSurrogate(text1.at(index1 + 1)) {
                character1 = scalarOfPair(character1, text1.at(index1 + 1))
                used1 = 2
            }
            if isHighSurrogate(character2) && isLowSurrogate(text2.at(index2 + 1)) {
                character2 = scalarOfPair(character2, text2.at(index2 + 1))
                used2 = 2
            }
            if flags.diacriticInsensitive && index1 > 0 {
                var skip1 = false, skip2 = false
                if buffer1.isEmpty && isGraphemeExtend(character1) {
                    character1 = character2
                    skip1 = true
                }
                if buffer2.isEmpty && isGraphemeExtend(character2) {
                    character2 = character1
                    skip2 = true
                }
                if skip1 != skip2 {
                    if skip1 {
                        index2 -= used2
                    }
                    if skip2 {
                        index1 -= used1
                    }
                }
            }
            if character1 != character2 {
                if buffer1.isEmpty {
                    let folded = foldCluster(character1, text1, index1, flags)
                    if !folded.characters.isEmpty {
                        buffer1 = folded.characters
                        used1 = folded.used
                        character1 = buffer1[0]
                        position1 = 1
                    }
                }
                if buffer1.isEmpty && !buffer2.isEmpty {
                    return localized?(localizedIndexes.0, localizedIndexes.1) ?? (character1 < character2 ? -1 : 1)
                }
                if buffer2.isEmpty && (buffer1.isEmpty || character1 != character2) {
                    let folded = foldCluster(character2, text2, index2, flags)
                    if !folded.characters.isEmpty {
                        buffer2 = folded.characters
                        used2 = folded.used
                        character2 = buffer2[0]
                        position2 = 1
                    }
                    if buffer2.isEmpty || character1 != character2 {
                        return localized?(localizedIndexes.0, localizedIndexes.1) ?? (character1 < character2 ? -1 : 1)
                    }
                }
            }
            if !buffer1.isEmpty && !buffer2.isEmpty {
                while position1 < buffer1.count && position2 < buffer2.count && buffer1[position1] == buffer2[position2] {
                    position1 += 1
                    position2 += 1
                }
                if position1 < buffer1.count && position2 < buffer2.count {
                    return localized?(localizedIndexes.0, localizedIndexes.1) ?? (buffer1[position1] < buffer2[position2] ? -1 : 1)
                }
            }
        }
        if !buffer1.isEmpty && position1 == buffer1.count {
            buffer1 = []
        }
        if !buffer2.isEmpty && position2 == buffer2.count {
            buffer2 = []
        }
        if buffer1.isEmpty {
            index1 += used1
        }
        if buffer2.isEmpty {
            index2 += used2
        }
        if buffer1.isEmpty && buffer2.isEmpty {
            localizedIndexes = (index1, index2)
        }
    }
    if flags.diacriticInsensitive {
        func skipMarks(_ text: StringUnits, _ index: inout Int) {
            while index < text.count {
                var character = text.at(index)
                if character < 0x80 {
                    break
                }
                if isHighSurrogate(character) && isLowSurrogate(text.at(index + 1)) {
                    character = scalarOfPair(character, text.at(index + 1))
                }
                if !isGraphemeExtend(character) {
                    break
                }
                index += character < 0x10000 ? 1 : 2
            }
        }
        skipMarks(text1, &index1)
        skipMarks(text2, &index2)
    }
    if let localized, !numericEquivalence, result != 0, index1 == length1, index2 == length2 {
        result = localized(forcedAt.0, forcedAt.1)
    }
    return index1 < length1 ? 1 : (index2 < length2 ? -1 : result)
}

/// The first match of `wanted` inside `range` of `units` (the last one with `backwards`), in
/// indexes of `units`; nil where there is none.
func findText(_ units: [UInt16], _ wanted: [UInt16], in range: Range<Int>, _ flags: ComparisonFlags) -> Range<Int>? {
    let lengthVariants = flags.caseInsensitive || flags.nonliteral || flags.diacriticInsensitive
    guard !wanted.isEmpty, !range.isEmpty, wanted.count <= range.count || lengthVariants else {
        return nil
    }
    let equalityOptions = lengthVariants || flags.widthInsensitive
    let backwardAnchor = flags.backwards && flags.anchored
    let limit = range.upperBound
    let text1 = StringUnits(units, start: 0, count: limit)
    let text2 = StringUnits(wanted)
    var from: Int, to: Int
    if flags.backwards {
        from = limit - (lengthVariants ? 1 : wanted.count)
        to = flags.anchored && !lengthVariants ? from : range.lowerBound
    } else {
        from = range.lowerBound
        to = flags.anchored ? from : limit - (lengthVariants ? 1 : wanted.count)
    }
    let delta = from <= to ? 1 : -1
    while true {
        var index1 = from, index2 = 0
        var matched: Bool
        if equalityOptions {
            matched = matchFolded(text1, text2, from: from, lowerBound: range.lowerBound, flags, end: &index1, wantedEnd: &index2)
        } else {
            while index2 < wanted.count && text1.at(index1) == text2.at(index2) {
                index1 += 1
                index2 += 1
            }
            matched = index2 == wanted.count
        }
        if matched {
            return !backwardAnchor || index1 == limit ? from..<index1 : nil
        }
        if from == to {
            return nil
        }
        from += delta
    }
}

private func isClusterJoiningContext(_ before: UInt32, _ character: UInt32) -> Bool {
    character == 0x034F || before == 0x034F || before == 0x200D || (before >= 0x1100 && before <= 0x11F9) || combiningClass(before) == 9
}

/// Whether `text2` matches at `from` of `text1` under options that let lengths differ; `end` is
/// where the match ends in `text1`.
private func matchFolded(_ text1: StringUnits, _ text2: StringUnits, from: Int, lowerBound: Int, _ flags: ComparisonFlags, end: inout Int,
                         wantedEnd: inout Int) -> Bool {
    let limit = text1.count, wantedLength = text2.count
    var index1 = from, index2 = 0
    var buffer1: [UInt32] = [], buffer2: [UInt32] = []
    var position1 = 0, position2 = 0
    var used1 = 1, used2 = 1
    scan: while index2 < wantedLength {
        var character1: UInt32, character2: UInt32
        if buffer1.isEmpty {
            character1 = text1.at(index1)
            if flags.caseInsensitive && foldsByOffset(character1, flags) {
                character1 += 0x20
            }
            used1 = 1
        } else {
            character1 = buffer1[position1]
            position1 += 1
        }
        if buffer2.isEmpty {
            character2 = text2.at(index2)
            if flags.caseInsensitive && foldsByOffset(character2, flags) {
                character2 += 0x20
            }
            used2 = 1
        } else {
            character2 = buffer2[position2]
            position2 += 1
        }
        if character1 != character2 {
            if character1 < 0x80 && character2 < 0x80 && !(flags.turkic && flags.caseInsensitive) {
                break scan
            }
            if isHighSurrogate(character1) && isLowSurrogate(text1.at(index1 + 1)) {
                character1 = scalarOfPair(character1, text1.at(index1 + 1))
                used1 = 2
            }
            if isHighSurrogate(character2) && isLowSurrogate(text2.at(index2 + 1)) {
                character2 = scalarOfPair(character2, text2.at(index2 + 1))
                used2 = 2
            }
            if flags.diacriticInsensitive && index1 > from {
                var skip1 = false, skip2 = false
                if buffer1.isEmpty && isGraphemeExtend(character1) {
                    character1 = character2
                    skip1 = true
                }
                if buffer2.isEmpty && isGraphemeExtend(character2) {
                    character2 = character1
                    skip2 = true
                }
                if skip1 != skip2 {
                    if skip1 {
                        index2 -= used2
                    }
                    if skip2 {
                        index1 -= used1
                    }
                }
            }
            if character1 != character2 {
                if buffer1.isEmpty {
                    let folded = foldCluster(character1, text1, index1, flags)
                    if !folded.characters.isEmpty {
                        buffer1 = folded.characters
                        used1 = folded.used
                        character1 = buffer1[0]
                        position1 = 1
                    }
                }
                if buffer1.isEmpty && !buffer2.isEmpty {
                    break scan
                }
                if buffer2.isEmpty && (buffer1.isEmpty || character1 != character2) {
                    let folded = foldCluster(character2, text2, index2, flags)
                    if folded.characters.isEmpty || character1 != folded.characters[0] {
                        break scan
                    }
                    buffer2 = folded.characters
                    used2 = folded.used
                    position2 = 1
                }
            }
            if !buffer1.isEmpty && !buffer2.isEmpty {
                while position1 < buffer1.count && position2 < buffer2.count && buffer1[position1] == buffer2[position2] {
                    position1 += 1
                    position2 += 1
                }
                if position1 < buffer1.count && position2 < buffer2.count {
                    break scan
                }
            }
        }
        if !buffer1.isEmpty && position1 == buffer1.count {
            buffer1 = []
        }
        if !buffer2.isEmpty && position2 == buffer2.count {
            buffer2 = []
        }
        if buffer1.isEmpty {
            index1 += used1
        }
        if buffer2.isEmpty {
            index2 += used2
        }
    }
    wantedEnd = index2
    // A trailing mark can be ignored at the limit, but the zero that
    // StringUnits.at returns there cannot count as a matched unit.
    guard index2 == wantedLength, index1 <= limit else {
        return false
    }
    var match = true
    if !buffer1.isEmpty {
        match = false
        if flags.diacriticInsensitive && buffer1[0] < 0x0510 {
            while position1 < buffer1.count && isGraphemeExtend(buffer1[position1]) {
                position1 += 1
            }
            if position1 == buffer1.count {
                index1 += used1
                match = true
            }
        }
    }
    if match && (flags.diacriticInsensitive || flags.nonliteral) && index1 < limit {
        var character = text1.at(index1)
        if isHighSurrogate(character) && isLowSurrogate(text1.at(index1 + 1)) {
            character = scalarOfPair(character, text1.at(index1 + 1))
        }
        if isGraphemeExtend(character) {
            if flags.diacriticInsensitive {
                if character < 0x10000 {
                    let base = text1.at(lowerBound)
                    if base < 0x0510 {
                        index1 += 1
                        while index1 < limit && isGraphemeExtend(text1.at(index1)) {
                            index1 += 1
                        }
                    }
                }
            } else {
                match = false
            }
        } else if !flags.diacriticInsensitive {
            let before = text1.at(index1 - 1)
            if isClusterJoiningContext(before, character) {
                let cluster = composedRange(of: text1, at: index1 - 1, grapheme: true)
                if index1 < cluster.upperBound {
                    match = false
                }
            }
        }
    }
    end = index1
    return match
}
