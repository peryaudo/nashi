// SPDX-License-Identifier: Apache-2.0
// The numeric values of text
// (https://developer.apple.com/documentation/foundation/nsstring/doublevalue, .../intvalue,
// .../integervalue, .../longlongvalue, .../boolvalue). What is skipped before a number, which
// digits count and where a number ends are the oracle's answers
// (docs/spec/Foundation/NSString.md, O-V and A12 to A15).

/// A tab, U+200B, or a space separator: what every numeric member skips at the start, the
/// members of `CharacterSet.whitespaces` that take one code unit.
private func isSkipped(_ unit: UInt16) -> Bool {
    unit == 0x09 || unit == 0x200B || isSpaceSeparator(UInt32(unit))
}

func isSpaceSeparator(_ scalar: UInt32) -> Bool {
    scalar == 0x20 || (scalar >= 0xA0 && assignedScalar(scalar)?.properties.generalCategory == .spaceSeparator)
}

/// The value of a decimal digit of any script that takes one code unit.
private func digit(_ unit: UInt16) -> Int? {
    if unit >= 0x30 && unit <= 0x39 {
        return Int(unit) - 0x30
    }
    guard unit >= 0x660, let scalar = assignedScalar(UInt32(unit)), scalar.properties.generalCategory == .decimalNumber, let value = scalar.properties.numericValue else {
        return nil
    }
    return Int(value)
}

private func skip(_ units: [UInt16], from index: Int) -> Int {
    var index = index
    while index < units.count && isSkipped(units[index]) {
        index += 1
    }
    return index
}

/// A decimal integer after what is skipped: a sign, which may be followed by more of what is
/// skipped, and digits. The result stays at the nearest end of `Int64` where it does not fit.
func integerValue(of units: [UInt16]) -> Int64 {
    var index = skip(units, from: 0)
    var negative = false
    if index < units.count && (units[index] == 0x2B || units[index] == 0x2D) {
        negative = units[index] == 0x2D
        index = skip(units, from: index + 1)
    }
    var magnitude: UInt64 = 0
    var overflow = false
    while index < units.count, let value = digit(units[index]) {
        let (product, carried) = magnitude.multipliedReportingOverflow(by: 10)
        let (sum, added) = product.addingReportingOverflow(UInt64(value))
        if carried || added {
            overflow = true
        }
        magnitude = sum
        index += 1
    }
    if negative {
        return overflow || magnitude > UInt64(Int64.max) + 1 ? Int64.min : Int64(truncatingIfNeeded: 0 &- magnitude)
    }
    return overflow || magnitude > UInt64(Int64.max) ? Int64.max : Int64(magnitude)
}

/// A decimal number after what is skipped: a sign, digits with at most one period among them,
/// and an exponent where digits follow its letter. The nearest `Double` is the result.
func doubleValue(of units: [UInt16]) -> Double {
    var index = skip(units, from: 0)
    var text: [UInt8] = []
    if index < units.count && (units[index] == 0x2B || units[index] == 0x2D) {
        text.append(UInt8(units[index]))
        index += 1
    }
    var digits = 0
    func takeDigits() {
        while index < units.count, let value = digit(units[index]) {
            text.append(UInt8(0x30 + value))
            digits += 1
            index += 1
        }
    }
    takeDigits()
    if index < units.count && units[index] == 0x2E {
        text.append(0x2E)
        index += 1
        takeDigits()
    }
    guard digits > 0 else {
        return 0
    }
    if text.last == 0x2E {
        text.removeLast()
    }
    if index < units.count && (units[index] == 0x65 || units[index] == 0x45) {
        var exponent: [UInt8] = [0x65]
        var ahead = index + 1
        if ahead < units.count && (units[ahead] == 0x2B || units[ahead] == 0x2D) {
            exponent.append(UInt8(units[ahead]))
            ahead += 1
        }
        var exponentDigits = 0
        while ahead < units.count, let value = digit(units[ahead]) {
            exponent.append(UInt8(0x30 + value))
            exponentDigits += 1
            ahead += 1
        }
        if exponentDigits > 0 {
            text.append(contentsOf: exponent)
        }
    }
    if text.first == 0x2E || (text.count > 1 && text[1] == 0x2E && (text[0] == 0x2B || text[0] == 0x2D)) {
        text.insert(0x30, at: text.first == 0x2E ? 0 : 1)
    }
    return Double(String(decoding: text, as: UTF8.self)) ?? 0
}

/// True for text that, after what is skipped, begins with one of `Y`, `y`, `T`, `t`, or with
/// an optional sign, any zeros and a digit from 1 to 9.
func boolValue(of units: [UInt16]) -> Bool {
    var index = skip(units, from: 0)
    guard index < units.count else {
        return false
    }
    if [0x59, 0x79, 0x54, 0x74].contains(units[index]) {
        return true
    }
    if units[index] == 0x2B || units[index] == 0x2D {
        index += 1
    }
    while index < units.count && units[index] == 0x30 {
        index += 1
    }
    return index < units.count && units[index] >= 0x31 && units[index] <= 0x39
}
