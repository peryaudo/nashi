// SPDX-License-Identifier: Apache-2.0
// Lowercase and uppercase of UTF-16 text without a locale
// (https://developer.apple.com/documentation/foundation/nsstring/lowercased, .../uppercased). The
// mappings of each character are the standard library's, for the characters of the target's
// Unicode version (StringUnicodeData.swift). When a capital sigma takes the final form, and the
// capitalizing of words, are in ThirdParty/swift-corelibs-foundation (CFStringCase.swift).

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

enum CaseMapping {
    case lower, upper, title
}

/// Appends what the character maps to, or the character itself where it has no mapping.
func appendMapped(_ value: UInt32, _ mapping: CaseMapping, to result: inout [UInt16]) {
    guard let scalar = Unicode.Scalar(value) else {
        result.append(UInt16(truncatingIfNeeded: value))
        return
    }
    let mapped: String? = isAssignedOnTarget(scalar) ? {
        switch mapping {
        case .lower: return mappingOnTarget(scalar.properties.lowercaseMapping)
        case .upper: return mappingOnTarget(scalar.properties.uppercaseMapping)
        case .title: return mappingOnTarget(scalar.properties.titlecaseMapping)
        }
    }() : nil
    result.append(contentsOf: (mapped ?? String(scalar)).utf16)
}

func lowercasedUnits(_ units: [UInt16]) -> [UInt16] {
    var result: [UInt16] = []
    var index = 0
    while index < units.count {
        let current = scalar(in: units, at: index)
        if current.value == 0x03A3 && isFinalSigma(units, at: index) {
            result.append(0x03C2)
        } else {
            appendMapped(current.value, .lower, to: &result)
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
        appendMapped(current.value, .upper, to: &result)
        index += current.count
    }
    return result
}

/// The categories that do not begin or end an NSString word (NSString.md A11, A29).
func isPassedOverForCase(_ value: UInt32) -> Bool {
    guard let scalar = assignedScalar(value) else { return false }
    switch scalar.properties.generalCategory {
    case .nonspacingMark, .enclosingMark, .format, .modifierLetter, .modifierSymbol:
        return true
    default:
        return value == 0x0027 || value == 0x2019
    }
}

func isCasedLetter(_ value: UInt32) -> Bool {
    guard let scalar = assignedScalar(value) else { return false }
    switch scalar.properties.generalCategory {
    case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter:
        return true
    default:
        // The simulator treats U+0295 as cased in context (NSString.md A11, A29).
        return value == 0x0295
    }
}
