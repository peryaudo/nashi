// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// When a capital sigma takes its final form, and the capitalizing of the words of UTF-16 text.
// Adapted from swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE:
// `CFUniCharGetConditionalCaseMappingFlags` of `Sources/CoreFoundation/CFUniChar.c` and
// `CFStringCapitalize` of `Sources/CoreFoundation/CFString.c`. Changed by Nashi: written in Swift,
// without a locale and the path for text of eight bits; the mappings of characters come from
// Nashi's StringCase.swift, as does the predicate for characters that are passed over.
// StringCaseTables.swift has the recorded cased-letter set. The oracle's answers are in
// docs/spec/Foundation/NSString.md (O-T, A11, A29).

/// Whether the capital sigma at `index` ends a word: it is not the first character, the nearest
/// character before it that is not passed over is a cased letter or there is none, and the
/// nearest such character after it is no cased letter.
func isFinalSigma(_ units: [UInt16], at index: Int) -> Bool {
    guard index > 0 else {
        return false
    }
    var before = index
    while before > 0 {
        let previous = scalar(in: units, before: before)
        before -= previous.count
        if !isPassedOverForCase(previous.value) {
            if !isCasedLetter(previous.value) {
                return false
            }
            break
        }
    }
    var after = index + 1
    while after < units.count {
        let next = scalar(in: units, at: after)
        after += next.count
        if !isPassedOverForCase(next.value) {
            return !isCasedLetter(next.value)
        }
    }
    return true
}

/// The first cased letter after a character that is not one takes its titlecase form and the
/// letters after it their lowercase form.
func capitalizedUnits(_ units: [UInt16]) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    var lastCased = false
    while index < units.count {
        let current = scalar(in: units, at: index)
        if lastCased && current.value == 0x03A3 && isFinalSigma(units, at: index) {
            result.append(0x03C2)
        } else {
            appendMapped(current.value, lastCased ? .lower : .title, to: &result)
        }
        if !isPassedOverForCase(current.value) {
            lastCased = isCasedLetter(current.value)
        }
        index += current.count
    }
    return result
}
