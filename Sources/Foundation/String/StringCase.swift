// SPDX-License-Identifier: Apache-2.0
// Case mapping of UTF-16 text without a locale
// (https://developer.apple.com/documentation/foundation/nsstring/lowercased, .../uppercased,
// .../capitalized). The mappings of each character are the standard library's. Where a word
// begins and when a capital sigma becomes the final form follow CFStringCapitalize in
// Sources/CoreFoundation/CFString.c and CFUniCharGetConditionalCaseMappingFlags in
// Sources/CoreFoundation/CFUniChar.c of swiftlang/swift-corelibs-foundation; the oracle's
// answers are in docs/spec/Foundation/NSString.md (O-T, A11).
// Parts of this file are adapted from those functions of swift-corelibs-foundation,
// Copyright Apple Inc. and the Swift project authors, Apache License v2.0 with Runtime
// Library Exception; the record is in THIRD_PARTY_NOTICES.md.

/// A character that neither begins nor ends a word: a mark, a format character, a modifier
/// letter or symbol, or an apostrophe.
private func isCaseIgnorable(_ scalar: UInt32) -> Bool {
    if scalar == 0x27 || scalar == 0x2019 {
        return true
    }
    guard let category = Unicode.Scalar(scalar)?.properties.generalCategory else {
        return false
    }
    switch category {
    case .nonspacingMark, .enclosingMark, .format, .modifierLetter, .modifierSymbol:
        return true
    default:
        return false
    }
}

private func isCasedLetter(_ scalar: UInt32) -> Bool {
    guard let category = Unicode.Scalar(scalar)?.properties.generalCategory else {
        return false
    }
    return category == .uppercaseLetter || category == .lowercaseLetter || category == .titlecaseLetter
}

/// The scalar that begins at `index` and the number of code units it takes; a surrogate
/// without its partner is taken as it is.
func scalar(in units: [UInt16], at index: Int) -> (value: UInt32, count: Int) {
    let unit = UInt32(units[index])
    if isHighSurrogate(unit) && index + 1 < units.count && isLowSurrogate(UInt32(units[index + 1])) {
        return (scalarOfPair(unit, UInt32(units[index + 1])), 2)
    }
    return (unit, 1)
}

func scalar(in units: [UInt16], before index: Int) -> (value: UInt32, count: Int) {
    let unit = UInt32(units[index - 1])
    if isLowSurrogate(unit) && index > 1 && isHighSurrogate(UInt32(units[index - 2])) {
        return (scalarOfPair(UInt32(units[index - 2]), unit), 2)
    }
    return (unit, 1)
}

/// Whether the capital sigma at `index` ends a word: a cased letter stands before it and none
/// after it, characters that are ignored for case not counting.
private func isFinalSigma(_ units: [UInt16], at index: Int) -> Bool {
    guard index > 0 else {
        return false
    }
    var before = index
    while before > 0 {
        let previous = scalar(in: units, before: before)
        before -= previous.count
        if !isCaseIgnorable(previous.value) {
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
        if !isCaseIgnorable(next.value) {
            return !isCasedLetter(next.value)
        }
    }
    return true
}

private enum CaseMapping {
    case lower, upper, title
}

private func append(_ value: UInt32, mapped mapping: CaseMapping, to result: inout [UInt16]) {
    guard let scalar = Unicode.Scalar(value) else {
        result.append(UInt16(truncatingIfNeeded: value))
        return
    }
    let properties = scalar.properties
    switch mapping {
    case .lower: result.append(contentsOf: properties.lowercaseMapping.utf16)
    case .upper: result.append(contentsOf: properties.uppercaseMapping.utf16)
    case .title: result.append(contentsOf: properties.titlecaseMapping.utf16)
    }
}

func lowercasedUnits(_ units: [UInt16]) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    while index < units.count {
        let current = scalar(in: units, at: index)
        if current.value == 0x03A3 && isFinalSigma(units, at: index) {
            result.append(0x03C2)
        } else {
            append(current.value, mapped: .lower, to: &result)
        }
        index += current.count
    }
    return result
}

func uppercasedUnits(_ units: [UInt16]) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    while index < units.count {
        let current = scalar(in: units, at: index)
        append(current.value, mapped: .upper, to: &result)
        index += current.count
    }
    return result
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
            append(current.value, mapped: lastCased ? .lower : .title, to: &result)
        }
        if !isCaseIgnorable(current.value) {
            lastCased = isCasedLetter(current.value)
        }
        index += current.count
    }
    return result
}
