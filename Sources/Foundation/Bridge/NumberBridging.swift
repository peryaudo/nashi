// SPDX-License-Identifier: Apache-2.0
// The conversions between the Swift numeric types and NSNumber: the conformances to
// _ObjectiveCBridgeable that the compiler and the runtime use for `as`, `as?`, `as!` and `is`,
// and what a number is inside AnyHashable. Neither has a documentation page; both are written
// from the overlay of Foundation as Apple published it (swiftlang/swift, swift-5.4-RELEASE,
// stdlib/public/Darwin/Foundation/NSNumber.swift) and from SE-0170
// (swiftlang/swift-evolution, proposals/0170-nsnumber_bridge.md): a value becomes the number
// `NSNumber(value:)` makes of it, and a number becomes a value of a type only when that type
// holds the number's value exactly, whatever type the number was made from. An integer type
// holds it when a number made of its accessor equals the number; Float and Double hold every
// value that is not a number as well. Where Objective-C returned nil or a number that does not
// fit against its declaration, the value is zero or false.

extension Int8: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Int8?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Int8")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Int8?) -> Bool {
        result = source.exact(source.int8Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Int8 {
        var result: Int8?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension UInt8: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt8?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to UInt8")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt8?) -> Bool {
        result = source.exact(source.uint8Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> UInt8 {
        var result: UInt8?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Int16: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Int16?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Int16")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Int16?) -> Bool {
        result = source.exact(source.int16Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Int16 {
        var result: Int16?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension UInt16: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt16?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to UInt16")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt16?) -> Bool {
        result = source.exact(source.uint16Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> UInt16 {
        var result: UInt16?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Int32: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Int32?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Int32")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Int32?) -> Bool {
        result = source.exact(source.int32Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Int32 {
        var result: Int32?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension UInt32: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt32?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to UInt32")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt32?) -> Bool {
        result = source.exact(source.uint32Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> UInt32 {
        var result: UInt32?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Int64: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Int64?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Int64")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Int64?) -> Bool {
        result = source.exact(source.int64Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Int64 {
        var result: Int64?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension UInt64: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt64?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to UInt64")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt64?) -> Bool {
        result = source.exact(source.uint64Value) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> UInt64 {
        var result: UInt64?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Int: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Int?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Int")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Int?) -> Bool {
        result = source.exact(source.intValue) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Int {
        var result: Int?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension UInt: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to UInt")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout UInt?) -> Bool {
        result = source.exact(source.uintValue) { NSNumber(value: $0) }
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> UInt {
        var result: UInt?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Float: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Float?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Float")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Float?) -> Bool {
        if source.floatValue.isNaN {
            result = source.floatValue
            return true
        }
        result = source.exactFloat
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Float {
        var result: Float?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Double: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Double?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Double")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Double?) -> Bool {
        if source.doubleValue.isNaN {
            result = source.doubleValue
            return true
        }
        result = source.exactDouble
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Double {
        var result: Double?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return 0
        }
        return result
    }
}

extension Bool: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber

    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Bool?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Unable to bridge NSNumber to Bool")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Bool?) -> Bool {
        result = source.exactBool
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Bool {
        var result: Bool?
        guard let source, _conditionallyBridgeFromObjectiveC(source, result: &result), let result else {
            return false
        }
        return result
    }
}

extension NSNumber {
    /// This number as a float when that loses nothing: an integer of 64 bits and a double must
    /// be exact, and every narrower type fits.
    fileprivate var exactFloat: Float? {
        switch contents {
        case .integer(let value): return Float(exactly: value)
        case .unsigned(let value): return Float(exactly: value)
        case .float(let value): return value.isNaN ? nil : value
        case .double(let value): return Float(exactly: value)
        }
    }
}

extension NSNumber: _HasCustomAnyHashableRepresentation {
    /// A Boolean number as its Bool, and any other as the first of Int64, UInt64 and Double
    /// that holds its value, so that a number and the Swift value it stands for are one key.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        if isBoolean {
            return AnyHashable(self === NSNumber.yes)
        }
        if let value = exact(int64Value, { NSNumber(value: $0) }) {
            return AnyHashable(value)
        }
        if let value = exact(uint64Value, { NSNumber(value: $0) }) {
            return AnyHashable(value)
        }
        return exact(doubleValue) { NSNumber(value: $0) }.map { AnyHashable($0) }
    }
}
