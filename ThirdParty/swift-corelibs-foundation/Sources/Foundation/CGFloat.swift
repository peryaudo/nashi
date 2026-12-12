// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2016, 2018 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The structure CGFloat
// (https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct): the basic type
// for floating-point values of Core Graphics, each member of which is the native value's own answer.
// Adapted from swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE: the structure and
// its conformances in `Sources/Foundation/CGFloat.swift`. Changed by Nashi: the native type is Double
// alone, as on 64-bit architectures, the only ones of the Nashi target; the structure is declared
// `@frozen` and BitwiseCopyable; the hash, the description and the mirror are those of the native
// value; and decoding does not try another type after a mismatch.
//
// Encoding writes the native value through a single-value container, so an encoder's strategies for
// Double apply (docs/spec/Foundation/JSONEncoder.md, T5). The raw significand is UInt, as the oracle
// records (docs/spec/Foundation/CGFloat.md), and a CVarArg is passed as its native double. Not
// declared: the initializers from NSNumber, and the conformances of other frameworks (Animatable,
// VectorArithmetic, CVAttachmentValueRepresentable).

@frozen
public struct CGFloat: BitwiseCopyable, Sendable {
    public typealias NativeType = Double

    public var native: NativeType

    public init() {
        native = 0
    }

    public init(_ value: CGFloat) {
        native = value.native
    }

    public init(_ value: Float) {
        native = NativeType(value)
    }

    public init(_ value: Double) {
        native = value
    }

#if arch(x86_64)
    public init(_ value: Float80) {
        native = NativeType(value)
    }
#endif

    public init(_ value: Int) {
        native = NativeType(value)
    }

    public init(bitPattern: UInt) {
        native = NativeType(bitPattern: UInt64(bitPattern))
    }

    public var bitPattern: UInt {
        UInt(native.bitPattern)
    }
}

extension CGFloat: BinaryFloatingPoint {
    public typealias RawSignificand = UInt
    public typealias RawExponent = UInt
    public typealias Exponent = Int
    public typealias Magnitude = CGFloat
    public typealias Stride = CGFloat

    public static var exponentBitCount: Int { NativeType.exponentBitCount }
    public static var significandBitCount: Int { NativeType.significandBitCount }

    public init(sign: FloatingPointSign, exponentBitPattern: UInt, significandBitPattern: UInt) {
        native = NativeType(sign: sign, exponentBitPattern: exponentBitPattern, significandBitPattern: UInt64(significandBitPattern))
    }

    public init(nan payload: RawSignificand, signaling: Bool) {
        native = NativeType(nan: NativeType.RawSignificand(payload), signaling: signaling)
    }

    public init(sign: FloatingPointSign, exponent: Int, significand: CGFloat) {
        native = NativeType(sign: sign, exponent: exponent, significand: significand.native)
    }

    public var exponentBitPattern: UInt { native.exponentBitPattern }
    public var significandBitPattern: UInt { UInt(native.significandBitPattern) }
    public var binade: CGFloat { CGFloat(native.binade) }
    public var significandWidth: Int { native.significandWidth }

    public static var nan: CGFloat { CGFloat(NativeType.nan) }
    public static var signalingNaN: CGFloat { CGFloat(NativeType.signalingNaN) }
    public static var infinity: CGFloat { CGFloat(NativeType.infinity) }
    public static var greatestFiniteMagnitude: CGFloat { CGFloat(NativeType.greatestFiniteMagnitude) }
    public static var pi: CGFloat { CGFloat(NativeType.pi) }
    public static var leastNormalMagnitude: CGFloat { CGFloat(NativeType.leastNormalMagnitude) }
    public static var leastNonzeroMagnitude: CGFloat { CGFloat(NativeType.leastNonzeroMagnitude) }

    public var ulp: CGFloat { CGFloat(native.ulp) }
    public var sign: FloatingPointSign { native.sign }
    public var exponent: Int { native.exponent }
    public var significand: CGFloat { CGFloat(native.significand) }
    public var nextUp: CGFloat { CGFloat(native.nextUp) }
    public var magnitude: CGFloat { CGFloat(native.magnitude) }

    public var isNormal: Bool { native.isNormal }
    public var isFinite: Bool { native.isFinite }
    public var isZero: Bool { native.isZero }
    public var isSubnormal: Bool { native.isSubnormal }
    public var isInfinite: Bool { native.isInfinite }
    public var isNaN: Bool { native.isNaN }
    public var isSignalingNaN: Bool { native.isSignalingNaN }
    public var isCanonical: Bool { native.isCanonical }

    public mutating func round(_ rule: FloatingPointRoundingRule) { native.round(rule) }
    public mutating func negate() { native.negate() }
    public mutating func formRemainder(dividingBy other: CGFloat) { native.formRemainder(dividingBy: other.native) }
    public mutating func formTruncatingRemainder(dividingBy other: CGFloat) { native.formTruncatingRemainder(dividingBy: other.native) }
    public mutating func formSquareRoot() { native.formSquareRoot() }
    public mutating func addProduct(_ lhs: CGFloat, _ rhs: CGFloat) { native.addProduct(lhs.native, rhs.native) }

    public func isEqual(to other: CGFloat) -> Bool { native.isEqual(to: other.native) }
    public func isLess(than other: CGFloat) -> Bool { native.isLess(than: other.native) }
    public func isLessThanOrEqualTo(_ other: CGFloat) -> Bool { native.isLessThanOrEqualTo(other.native) }

    public static func == (lhs: CGFloat, rhs: CGFloat) -> Bool { lhs.native == rhs.native }
    public static func < (lhs: CGFloat, rhs: CGFloat) -> Bool { lhs.native < rhs.native }

    public static prefix func - (operand: CGFloat) -> CGFloat { CGFloat(-operand.native) }
    public static func + (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native + rhs.native) }
    public static func - (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native - rhs.native) }
    public static func * (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native * rhs.native) }
    public static func / (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native / rhs.native) }
    public static func += (lhs: inout CGFloat, rhs: CGFloat) { lhs.native += rhs.native }
    public static func -= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native -= rhs.native }
    public static func *= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native *= rhs.native }
    public static func /= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native /= rhs.native }

    public func distance(to other: CGFloat) -> CGFloat { CGFloat(native.distance(to: other.native)) }
    public func advanced(by amount: CGFloat) -> CGFloat { CGFloat(native.advanced(by: amount.native)) }

    public init(floatLiteral value: NativeType) {
        native = value
    }

    public init(integerLiteral value: Int) {
        native = NativeType(value)
    }
}

extension CGFloat: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(native)
    }
}

extension CGFloat: CustomStringConvertible {
    public var description: String { native.description }
}

extension CGFloat: CustomReflectable {
    public var customMirror: Mirror { Mirror(reflecting: native) }
}

extension CGFloat: Codable {
    public init(from decoder: any Decoder) throws {
        native = try decoder.singleValueContainer().decode(NativeType.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(native)
    }
}

extension CGFloat: CVarArg, _CVarArgPassedAsDouble, _CVarArgAligned {
    public var _cVarArgEncoding: [Int] { native._cVarArgEncoding }
    public var _cVarArgAlignment: Int { native._cVarArgAlignment }
}

extension Double {
    public init(_ other: CGFloat) {
        self = other.native
    }
}
