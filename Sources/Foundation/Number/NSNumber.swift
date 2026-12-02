// SPDX-License-Identifier: Apache-2.0
// The number class, declared from https://developer.apple.com/documentation/foundation/nsnumber
// and the pages of its members, and the initializers that Int, Double and Bool take from a
// number (docs/spec/Foundation/NSNumber.md). The selectors are those of the Objective-C side of
// the same pages; `decimalValue` and `compare(_:)` carry none yet, since Decimal and
// ComparisonResult are Swift types that Objective-C cannot express here. The pages spell the
// type of the `signed char` members CChar, which is Int8 on iOS; they are declared with Int8, so
// that the overload does not depend on what CChar names on the host.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSNumber)
open class NSNumber: NSValue, @unchecked Sendable {
    @objc(initWithBool:)
    public init(value: Bool) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithChar:)
    public init(value: Int8) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithUnsignedChar:)
    public init(value: UInt8) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithShort:)
    public init(value: Int16) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithUnsignedShort:)
    public init(value: UInt16) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithInt:)
    public init(value: Int32) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithUnsignedInt:)
    public init(value: UInt32) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithInteger:)
    public init(value: Int) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithUnsignedInteger:)
    public init(value: UInt) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithLongLong:)
    public init(value: Int64) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithUnsignedLongLong:)
    public init(value: UInt64) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithFloat:)
    public init(value: Float) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @objc(initWithDouble:)
    public init(value: Double) {
        nashiUnimplemented("NSNumber.init(value:)")
    }

    @nonobjc
    public required convenience init(booleanLiteral value: Bool) {
        nashiUnimplemented("NSNumber.init(booleanLiteral:)")
    }

    @nonobjc
    public required convenience init(floatLiteral value: Double) {
        nashiUnimplemented("NSNumber.init(floatLiteral:)")
    }

    @nonobjc
    public required convenience init(integerLiteral value: Int) {
        nashiUnimplemented("NSNumber.init(integerLiteral:)")
    }

    @objc(boolValue)
    open var boolValue: Bool { nashiUnimplemented("NSNumber.boolValue") }

    @objc(charValue)
    open var int8Value: Int8 { nashiUnimplemented("NSNumber.int8Value") }

    @objc(unsignedCharValue)
    open var uint8Value: UInt8 { nashiUnimplemented("NSNumber.uint8Value") }

    @objc(shortValue)
    open var int16Value: Int16 { nashiUnimplemented("NSNumber.int16Value") }

    @objc(unsignedShortValue)
    open var uint16Value: UInt16 { nashiUnimplemented("NSNumber.uint16Value") }

    @objc(intValue)
    open var int32Value: Int32 { nashiUnimplemented("NSNumber.int32Value") }

    @objc(unsignedIntValue)
    open var uint32Value: UInt32 { nashiUnimplemented("NSNumber.uint32Value") }

    @objc(integerValue)
    open var intValue: Int { nashiUnimplemented("NSNumber.intValue") }

    @objc(unsignedIntegerValue)
    open var uintValue: UInt { nashiUnimplemented("NSNumber.uintValue") }

    @objc(longLongValue)
    open var int64Value: Int64 { nashiUnimplemented("NSNumber.int64Value") }

    @objc(unsignedLongLongValue)
    open var uint64Value: UInt64 { nashiUnimplemented("NSNumber.uint64Value") }

    @objc(floatValue)
    open var floatValue: Float { nashiUnimplemented("NSNumber.floatValue") }

    @objc(doubleValue)
    open var doubleValue: Double { nashiUnimplemented("NSNumber.doubleValue") }

    open var decimalValue: Decimal { nashiUnimplemented("NSNumber.decimalValue") }

    @objc
    open var stringValue: String { nashiUnimplemented("NSNumber.stringValue") }

    @objc(descriptionWithLocale:)
    @discardableResult
    open func description(withLocale locale: Any?) -> String {
        nashiUnimplemented("NSNumber.description(withLocale:)")
    }

    @discardableResult
    open func compare(_ otherNumber: NSNumber) -> ComparisonResult {
        nashiUnimplemented("NSNumber.compare(_:)")
    }

    @objc(isEqualToNumber:)
    @discardableResult
    open func isEqual(to number: NSNumber) -> Bool {
        nashiUnimplemented("NSNumber.isEqual(to:)")
    }
}

extension NSNumber: ExpressibleByBooleanLiteral, ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral {}

extension Int {
    public init(truncating number: NSNumber) {
        nashiUnimplemented("Int.init(truncating:)")
    }

    public init?(exactly number: NSNumber) {
        nashiUnimplemented("Int.init(exactly:)")
    }

    @available(swift, deprecated: 4, renamed: "init(truncating:)")
    public init(_ number: NSNumber) {
        nashiUnimplemented("Int.init(_:)")
    }
}

extension Double {
    public init(truncating number: NSNumber) {
        nashiUnimplemented("Double.init(truncating:)")
    }

    public init?(exactly number: NSNumber) {
        nashiUnimplemented("Double.init(exactly:)")
    }

    @available(swift, deprecated: 4, renamed: "init(truncating:)")
    public init(_ number: NSNumber) {
        nashiUnimplemented("Double.init(_:)")
    }
}

extension Bool {
    public init(truncating number: NSNumber) {
        nashiUnimplemented("Bool.init(truncating:)")
    }

    public init?(exactly number: NSNumber) {
        nashiUnimplemented("Bool.init(exactly:)")
    }

    @available(swift, deprecated: 4, renamed: "init(truncating:)")
    public init(_ number: NSNumber) {
        nashiUnimplemented("Bool.init(_:)")
    }
}
