// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The type a number is stored as where its value decides it, the low word of the integer of 128
// bits a floating-point number converts to, and the hash of a number. Adapted from
// swiftlang/swift-corelibs-foundation, branch main as fetched on 2026-12-02: `_CFNumberCreate`,
// `cvtFloat64ToSInt128` and `__CFNumberHash` of `Sources/CoreFoundation/CFNumber.c`, and
// `CFSInt128Struct`, `_CFHashInt` and `_CFHashDouble` of
// `Sources/CoreFoundation/include/ForFoundationOnly.h`. Changed by Nashi: written in Swift; an
// integer above the largest signed one of 64 bits is stored as an unsigned one of 64 bits, not as
// one of 128; only the low word is made, and kept within its type; a hash that C leaves undefined,
// that of a number that is infinite or not a number, is 0. What a number answers is in
// docs/spec/Foundation/NSNumber.md (A14, C13, N16).

/// The encoding of the type `value` is stored as: the signed integer of 64 bits, or the wider type
/// when that does not hold it.
func storedEncoding(_ value: UInt64) -> StaticString {
    value > UInt64(Int64.max) ? "Q" : "q"
}

/// Whether `value` is stored as a double: a float that is not a number or is infinite is
/// CoreFoundation's constant for it, which is one.
func isStoredAsDouble(_ value: Float) -> Bool {
    !value.isFinite
}

/// 2^64, by which the two words of an integer of 128 bits differ.
private let wordWidth = 18_446_744_073_709_551_616.0

/// The low 64 bits of `value` as a signed integer of 128 bits: the high word is the floor of the
/// value over 2^64, and the low word what is left.
func lowWordOfInt128(_ value: Double) -> UInt64 {
    let limit = 170_141_183_460_469_231_731_687_303_715_884_105_728.0
    if value < -limit {
        return 0
    }
    if value >= limit {
        return .max
    }
    let high = (value / wordWidth).rounded(.down)
    let low = value - high * wordWidth
    if low.isNaN || low <= 0 {
        return 0
    }
    return low >= wordWidth ? .max : UInt64(low)
}

private let hashFactor: UInt = 2_654_435_761

/// The magnitude times a factor.
private func hashOfInteger(_ value: Int32) -> UInt {
    UInt(value.magnitude) &* hashFactor
}

/// The hash of the nearest integer plus what remains of the value, scaled to the width of the hash.
private func hashOfDouble(_ value: Double) -> UInt {
    let magnitude = value.magnitude
    let nearest = (magnitude + 0.5).rounded(.down)
    let whole = nearest.truncatingRemainder(dividingBy: wordWidth)
    let hash = hashFactor &* (whole.isFinite ? UInt(whole) : 0)
    let fraction = (magnitude - nearest) * wordWidth
    if fraction < 0 {
        return hash &- UInt(-fraction)
    }
    return fraction > 0 ? hash &+ UInt(fraction) : hash
}

extension NSNumber {
    /// The hash of the integer for the three narrow types, and of the value as a double for the
    /// others.
    var hashByStoredType: Int {
        switch UInt8(bitPattern: encoding.pointee) {
        case UInt8(ascii: "c"), UInt8(ascii: "s"), UInt8(ascii: "i"):
            return Int(bitPattern: hashOfInteger(int32Value))
        default:
            return Int(bitPattern: hashOfDouble(doubleValue))
        }
    }
}
