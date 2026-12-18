// SPDX-License-Identifier: Apache-2.0
// The area Foundation/ByteOrder (docs/spec/Foundation/ByteOrder.md).
// https://developer.apple.com/documentation/foundation/byte-order-utilities
// https://developer.apple.com/documentation/foundation/byte-order-constants

internal import NashiRuntime

public var NS_UnknownByteOrder: Int {
    nashiUnimplemented("NS_UnknownByteOrder")
}

public var NS_LittleEndian: Int {
    nashiUnimplemented("NS_LittleEndian")
}

public var NS_BigEndian: Int {
    nashiUnimplemented("NS_BigEndian")
}

public struct NSSwappedFloat: Sendable, BitwiseCopyable {
    public init() {
        nashiUnimplemented("NSSwappedFloat.init()")
    }

    public init(v: UInt32) {
        nashiUnimplemented("NSSwappedFloat.init(v:)")
    }

    public var v: UInt32 {
        get { nashiUnimplemented("NSSwappedFloat.v") }
        set { nashiUnimplemented("NSSwappedFloat.v") }
    }
}

public struct NSSwappedDouble: Sendable, BitwiseCopyable {
    public init() {
        nashiUnimplemented("NSSwappedDouble.init()")
    }

    public init(v: UInt64) {
        nashiUnimplemented("NSSwappedDouble.init(v:)")
    }

    public var v: UInt64 {
        get { nashiUnimplemented("NSSwappedDouble.v") }
        set { nashiUnimplemented("NSSwappedDouble.v") }
    }
}

public func NSHostByteOrder() -> Int {
    nashiUnimplemented("NSHostByteOrder()")
}

public func NSSwapDouble(_ x: NSSwappedDouble) -> NSSwappedDouble {
    nashiUnimplemented("NSSwapDouble(_:)")
}

public func NSSwapFloat(_ x: NSSwappedFloat) -> NSSwappedFloat {
    nashiUnimplemented("NSSwapFloat(_:)")
}

public func NSSwapInt(_ inv: UInt32) -> UInt32 {
    nashiUnimplemented("NSSwapInt(_:)")
}

public func NSSwapLong(_ inv: UInt) -> UInt {
    nashiUnimplemented("NSSwapLong(_:)")
}

public func NSSwapLongLong(_ inv: UInt64) -> UInt64 {
    nashiUnimplemented("NSSwapLongLong(_:)")
}

public func NSSwapShort(_ inv: UInt16) -> UInt16 {
    nashiUnimplemented("NSSwapShort(_:)")
}

public func NSConvertHostDoubleToSwapped(_ x: Double) -> NSSwappedDouble {
    nashiUnimplemented("NSConvertHostDoubleToSwapped(_:)")
}

public func NSConvertHostFloatToSwapped(_ x: Float) -> NSSwappedFloat {
    nashiUnimplemented("NSConvertHostFloatToSwapped(_:)")
}

public func NSConvertSwappedDoubleToHost(_ x: NSSwappedDouble) -> Double {
    nashiUnimplemented("NSConvertSwappedDoubleToHost(_:)")
}

public func NSConvertSwappedFloatToHost(_ x: NSSwappedFloat) -> Float {
    nashiUnimplemented("NSConvertSwappedFloatToHost(_:)")
}

public func NSSwapHostDoubleToBig(_ x: Double) -> NSSwappedDouble {
    nashiUnimplemented("NSSwapHostDoubleToBig(_:)")
}

public func NSSwapHostDoubleToLittle(_ x: Double) -> NSSwappedDouble {
    nashiUnimplemented("NSSwapHostDoubleToLittle(_:)")
}

public func NSSwapHostFloatToBig(_ x: Float) -> NSSwappedFloat {
    nashiUnimplemented("NSSwapHostFloatToBig(_:)")
}

public func NSSwapHostFloatToLittle(_ x: Float) -> NSSwappedFloat {
    nashiUnimplemented("NSSwapHostFloatToLittle(_:)")
}

public func NSSwapHostIntToBig(_ x: UInt32) -> UInt32 {
    nashiUnimplemented("NSSwapHostIntToBig(_:)")
}

public func NSSwapHostIntToLittle(_ x: UInt32) -> UInt32 {
    nashiUnimplemented("NSSwapHostIntToLittle(_:)")
}

public func NSSwapHostLongLongToBig(_ x: UInt64) -> UInt64 {
    nashiUnimplemented("NSSwapHostLongLongToBig(_:)")
}

public func NSSwapHostLongLongToLittle(_ x: UInt64) -> UInt64 {
    nashiUnimplemented("NSSwapHostLongLongToLittle(_:)")
}

public func NSSwapHostLongToBig(_ x: UInt) -> UInt {
    nashiUnimplemented("NSSwapHostLongToBig(_:)")
}

public func NSSwapHostLongToLittle(_ x: UInt) -> UInt {
    nashiUnimplemented("NSSwapHostLongToLittle(_:)")
}

public func NSSwapHostShortToBig(_ x: UInt16) -> UInt16 {
    nashiUnimplemented("NSSwapHostShortToBig(_:)")
}

public func NSSwapHostShortToLittle(_ x: UInt16) -> UInt16 {
    nashiUnimplemented("NSSwapHostShortToLittle(_:)")
}

public func NSSwapBigDoubleToHost(_ x: NSSwappedDouble) -> Double {
    nashiUnimplemented("NSSwapBigDoubleToHost(_:)")
}

public func NSSwapBigFloatToHost(_ x: NSSwappedFloat) -> Float {
    nashiUnimplemented("NSSwapBigFloatToHost(_:)")
}

public func NSSwapBigIntToHost(_ x: UInt32) -> UInt32 {
    nashiUnimplemented("NSSwapBigIntToHost(_:)")
}

public func NSSwapBigLongLongToHost(_ x: UInt64) -> UInt64 {
    nashiUnimplemented("NSSwapBigLongLongToHost(_:)")
}

public func NSSwapBigLongToHost(_ x: UInt) -> UInt {
    nashiUnimplemented("NSSwapBigLongToHost(_:)")
}

public func NSSwapBigShortToHost(_ x: UInt16) -> UInt16 {
    nashiUnimplemented("NSSwapBigShortToHost(_:)")
}

public func NSSwapLittleDoubleToHost(_ x: NSSwappedDouble) -> Double {
    nashiUnimplemented("NSSwapLittleDoubleToHost(_:)")
}

public func NSSwapLittleFloatToHost(_ x: NSSwappedFloat) -> Float {
    nashiUnimplemented("NSSwapLittleFloatToHost(_:)")
}

public func NSSwapLittleIntToHost(_ x: UInt32) -> UInt32 {
    nashiUnimplemented("NSSwapLittleIntToHost(_:)")
}

public func NSSwapLittleLongLongToHost(_ x: UInt64) -> UInt64 {
    nashiUnimplemented("NSSwapLittleLongLongToHost(_:)")
}

public func NSSwapLittleLongToHost(_ x: UInt) -> UInt {
    nashiUnimplemented("NSSwapLittleLongToHost(_:)")
}

public func NSSwapLittleShortToHost(_ x: UInt16) -> UInt16 {
    nashiUnimplemented("NSSwapLittleShortToHost(_:)")
}
