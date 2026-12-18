// SPDX-License-Identifier: Apache-2.0
// The area Foundation/ByteOrder (docs/spec/Foundation/ByteOrder.md).
// https://developer.apple.com/documentation/foundation/byte-order-utilities
// https://developer.apple.com/documentation/foundation/byte-order-constants

public var NS_UnknownByteOrder: Int {
    0
}

public var NS_LittleEndian: Int {
    1
}

public var NS_BigEndian: Int {
    2
}

public func NSHostByteOrder() -> Int {
    #if _endian(little)
    return NS_LittleEndian
    #else
    return NS_BigEndian
    #endif
}

public func NSSwapDouble(_ x: NSSwappedDouble) -> NSSwappedDouble {
    NSSwappedDouble(v: x.v.byteSwapped)
}

public func NSSwapFloat(_ x: NSSwappedFloat) -> NSSwappedFloat {
    NSSwappedFloat(v: x.v.byteSwapped)
}

public func NSSwapInt(_ inv: UInt32) -> UInt32 {
    inv.byteSwapped
}

public func NSSwapLong(_ inv: UInt) -> UInt {
    inv.byteSwapped
}

public func NSSwapLongLong(_ inv: UInt64) -> UInt64 {
    inv.byteSwapped
}

public func NSSwapShort(_ inv: UInt16) -> UInt16 {
    inv.byteSwapped
}

public func NSConvertHostDoubleToSwapped(_ x: Double) -> NSSwappedDouble {
    NSSwappedDouble(v: x.bitPattern)
}

public func NSConvertHostFloatToSwapped(_ x: Float) -> NSSwappedFloat {
    NSSwappedFloat(v: x.bitPattern)
}

public func NSConvertSwappedDoubleToHost(_ x: NSSwappedDouble) -> Double {
    Double(bitPattern: x.v)
}

public func NSConvertSwappedFloatToHost(_ x: NSSwappedFloat) -> Float {
    Float(bitPattern: x.v)
}

public func NSSwapHostDoubleToBig(_ x: Double) -> NSSwappedDouble {
    NSSwappedDouble(v: x.bitPattern.bigEndian)
}

public func NSSwapHostDoubleToLittle(_ x: Double) -> NSSwappedDouble {
    NSSwappedDouble(v: x.bitPattern.littleEndian)
}

public func NSSwapHostFloatToBig(_ x: Float) -> NSSwappedFloat {
    NSSwappedFloat(v: x.bitPattern.bigEndian)
}

public func NSSwapHostFloatToLittle(_ x: Float) -> NSSwappedFloat {
    NSSwappedFloat(v: x.bitPattern.littleEndian)
}

public func NSSwapHostIntToBig(_ x: UInt32) -> UInt32 {
    x.bigEndian
}

public func NSSwapHostIntToLittle(_ x: UInt32) -> UInt32 {
    x.littleEndian
}

public func NSSwapHostLongLongToBig(_ x: UInt64) -> UInt64 {
    x.bigEndian
}

public func NSSwapHostLongLongToLittle(_ x: UInt64) -> UInt64 {
    x.littleEndian
}

public func NSSwapHostLongToBig(_ x: UInt) -> UInt {
    x.bigEndian
}

public func NSSwapHostLongToLittle(_ x: UInt) -> UInt {
    x.littleEndian
}

public func NSSwapHostShortToBig(_ x: UInt16) -> UInt16 {
    x.bigEndian
}

public func NSSwapHostShortToLittle(_ x: UInt16) -> UInt16 {
    x.littleEndian
}

public func NSSwapBigDoubleToHost(_ x: NSSwappedDouble) -> Double {
    Double(bitPattern: UInt64(bigEndian: x.v))
}

public func NSSwapBigFloatToHost(_ x: NSSwappedFloat) -> Float {
    Float(bitPattern: UInt32(bigEndian: x.v))
}

public func NSSwapBigIntToHost(_ x: UInt32) -> UInt32 {
    UInt32(bigEndian: x)
}

public func NSSwapBigLongLongToHost(_ x: UInt64) -> UInt64 {
    UInt64(bigEndian: x)
}

public func NSSwapBigLongToHost(_ x: UInt) -> UInt {
    UInt(bigEndian: x)
}

public func NSSwapBigShortToHost(_ x: UInt16) -> UInt16 {
    UInt16(bigEndian: x)
}

public func NSSwapLittleDoubleToHost(_ x: NSSwappedDouble) -> Double {
    Double(bitPattern: UInt64(littleEndian: x.v))
}

public func NSSwapLittleFloatToHost(_ x: NSSwappedFloat) -> Float {
    Float(bitPattern: UInt32(littleEndian: x.v))
}

public func NSSwapLittleIntToHost(_ x: UInt32) -> UInt32 {
    UInt32(littleEndian: x)
}

public func NSSwapLittleLongLongToHost(_ x: UInt64) -> UInt64 {
    UInt64(littleEndian: x)
}

public func NSSwapLittleLongToHost(_ x: UInt) -> UInt {
    UInt(littleEndian: x)
}

public func NSSwapLittleShortToHost(_ x: UInt16) -> UInt16 {
    UInt16(littleEndian: x)
}
