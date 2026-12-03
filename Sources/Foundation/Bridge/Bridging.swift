// SPDX-License-Identifier: Apache-2.0
// The conversions between Swift's String and NSString and between Array and NSArray, in both
// directions: the conformances to _ObjectiveCBridgeable that the compiler and the runtime use
// for `as`, `as?`, `as!` and for every Objective-C declaration that names one of the two
// classes. The protocol and what each requirement must do are stated in the standard library's
// sources (swiftlang/swift, stdlib/public/core/BridgeObjectiveC.swift); the standard library
// also holds the objects a String and an Array become, and reads a foreign NSString or NSArray
// through the primitive methods of the class (NSString.m, NSArray.m).

@_spi(Foundation) import Swift

extension String: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        unsafeDowncast(_bridgeToObjectiveCImpl(), to: NSString.self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout String?) {
        result = String(_cocoaString: source)
    }

    /// Every NSString is a String, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout String?) -> Bool {
        result = String(_cocoaString: source)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the
    /// requirement lets the conformance choose a value for it, and the empty string is the one.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> String {
        guard let source else {
            return String()
        }
        return String(_cocoaString: source)
    }
}

/// A Substring bridges by way of the String of its text, as the overlay has it
/// (stdlib/public/Darwin/Foundation/String.swift of swiftlang/swift, release 5.4).
extension Substring: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        String(self)._bridgeToObjectiveC()
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout Substring?) {
        result = String(_cocoaString: source)[...]
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout Substring?) -> Bool {
        result = String(_cocoaString: source)[...]
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> Substring {
        String._unconditionallyBridgeFromObjectiveC(source)[...]
    }
}

extension Array: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSArray

    public func _bridgeToObjectiveC() -> NSArray {
        unsafeDowncast(_bridgeToObjectiveCImpl(), to: NSArray.self)
    }

    /// The elements of an immutable copy of `source`, as objects.
    private static func objects(of source: NSArray) -> [AnyObject] {
        [AnyObject](_immutableCocoaArray: source.copy(with: nil) as AnyObject)
    }

    /// May leave the check of each element to the time it is read, which it does where the
    /// elements are objects.
    public static func _forceBridgeFromObjectiveC(_ source: NSArray, result: inout Array?) {
        if let native = _bridgeFromObjectiveCAdoptingNativeStorageOf(source) {
            result = native
        } else {
            result = _arrayForceCast(objects(of: source))
        }
    }

    /// Checks every element now: nil unless each converts to `Element`.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSArray, result: inout Array?) -> Bool {
        if let native = _bridgeFromObjectiveCAdoptingNativeStorageOf(source) {
            result = native
        } else {
            result = _arrayConditionalCast(objects(of: source))
        }
        return result != nil
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the
    /// requirement names the empty array as the value for it.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSArray?) -> Array {
        guard let source else {
            return Array()
        }
        var result: Array?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
