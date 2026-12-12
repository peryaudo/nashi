// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The conversions between Swift's String and NSString, between Array and NSArray, between
// Dictionary and NSDictionary and between Set and NSSet, in both directions, and of AnyHashable to
// the object it holds: the conformances to _ObjectiveCBridgeable that the compiler and the runtime
// use for `as`, `as?`, `as!` and for every Objective-C declaration that names one of the classes.
// Adapted from swiftlang/swift, tag swift-5.4-RELEASE: the conformances of String and Substring in
// `stdlib/public/Darwin/Foundation/String.swift`, of Array in
// `stdlib/public/Darwin/Foundation/NSArray.swift`, of Dictionary in
// `stdlib/public/Darwin/Foundation/NSDictionary.swift`, of Set in
// `stdlib/public/Darwin/Foundation/NSSet.swift` and of AnyHashable in
// `stdlib/public/Darwin/Foundation/Foundation.swift`. Changed by Nashi: a conditional conversion
// adopts native storage too; the entries of a dictionary and the members of a set are converted one
// by one, with no buffer rebound in place; of keys that convert to one key the last read stays, and
// of such members the first.
//
// The protocol and what each requirement must do are stated in the standard library's sources
// (swiftlang/swift, stdlib/public/core/BridgeObjectiveC.swift); the standard library also holds the
// objects a String, an Array and a Dictionary become, and reads a foreign NSString, NSArray,
// NSDictionary or NSSet through the primitive methods of the class, which are Nashi's, below
// Sources/Foundation.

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

/// A Substring bridges by way of the String of its text.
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

/// https://developer.apple.com/documentation/swift/dictionary, "Bridging Between Dictionary and
/// NSDictionary" (docs/spec/Foundation/NSDictionary.md, D42): a conversion from NSDictionary
/// takes an immutable copy first, so later changes of a mutable source do not reach it (B4).
extension Dictionary: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSDictionary

    public func _bridgeToObjectiveC() -> NSDictionary {
        unsafeDowncast(_bridgeToObjectiveCImpl(), to: NSDictionary.self)
    }

    /// The entries of an immutable copy of `source`, as objects, read through its primitive
    /// methods when they are reached.
    private static func entries(of source: NSDictionary) -> [NSObject: AnyObject] {
        [NSObject: AnyObject](_immutableCocoaDictionary: source.copy(with: nil) as AnyObject)
    }

    /// Where keys and values are objects, leaves the check of each to the time it is read; of
    /// keys that convert to one key, the last read stays.
    public static func _forceBridgeFromObjectiveC(_ source: NSDictionary, result: inout Dictionary?) {
        if let native = _bridgeFromObjectiveCAdoptingNativeStorageOf(source) {
            result = native
            return
        }
        let objects = entries(of: source)
        if _isBridgedVerbatimToObjectiveC(Key.self) && _isBridgedVerbatimToObjectiveC(Value.self) {
            result = _dictionaryDownCast(objects)
            return
        }
        var converted = Dictionary(minimumCapacity: objects.count)
        for (key, value) in objects {
            converted[key as! Key] = (value as! Value)
        }
        result = converted
    }

    /// Checks every entry now: nil unless each key converts to `Key` and each value to `Value`.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSDictionary, result: inout Dictionary?) -> Bool {
        if let native = _bridgeFromObjectiveCAdoptingNativeStorageOf(source) {
            result = native
            return true
        }
        let objects = entries(of: source)
        if _isBridgedVerbatimToObjectiveC(Key.self) && _isBridgedVerbatimToObjectiveC(Value.self) {
            result = _dictionaryDownCastConditional(objects)
            return result != nil
        }
        var converted = Dictionary(minimumCapacity: objects.count)
        for (key, value) in objects {
            guard let key = key as? Key, let value = value as? Value else {
                result = nil
                return false
            }
            converted[key] = value
        }
        result = converted
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the
    /// requirement names the empty dictionary as the value for it.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDictionary?) -> Dictionary {
        guard let source else {
            return Dictionary()
        }
        var result: Dictionary?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}

/// https://developer.apple.com/documentation/swift/set, "Bridging Between Set and NSSet"
/// (docs/spec/Foundation/NSSet.md, D42 to D45): a conversion from NSSet takes an immutable copy
/// first, so later changes of a mutable source do not reach it (B4); the members of any other
/// element type than an object are converted one by one.
extension Set: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSSet

    public func _bridgeToObjectiveC() -> NSSet {
        unsafeDowncast(_bridgeToObjectiveCImpl(), to: NSSet.self)
    }

    /// The members of an immutable copy of `source`, as objects, read through its primitive
    /// methods when they are reached.
    private static func members(of source: NSSet) -> Set<NSObject> {
        Set<NSObject>(_immutableCocoaSet: source.copy(with: nil) as AnyObject)
    }

    /// Where the members are objects, leaves the check of each to the time it is read; of members
    /// that convert to one element, the first read stays (D45: two strings that are different
    /// as NSString and equal as String are one).
    public static func _forceBridgeFromObjectiveC(_ source: NSSet, result: inout Set?) {
        if let native = _bridgeFromObjectiveCAdoptingNativeStorageOf(source) {
            result = native
            return
        }
        let objects = members(of: source)
        if _isBridgedVerbatimToObjectiveC(Element.self) {
            result = _setDownCast(objects)
            return
        }
        var converted = Set(minimumCapacity: objects.count)
        for member in objects {
            converted.insert(member as! Element)
        }
        result = converted
    }

    /// Checks every member now: nil unless each converts to `Element`.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSSet, result: inout Set?) -> Bool {
        if let native = _bridgeFromObjectiveCAdoptingNativeStorageOf(source) {
            result = native
            return true
        }
        let objects = members(of: source)
        if _isBridgedVerbatimToObjectiveC(Element.self) {
            result = _setDownCastConditional(objects)
            return result != nil
        }
        var converted = Set(minimumCapacity: objects.count)
        for member in objects {
            guard let element = member as? Element else {
                result = nil
                return false
            }
            converted.insert(element)
        }
        result = converted
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the
    /// requirement names the empty set as the value for it (D45).
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSSet?) -> Set {
        guard let source else {
            return Set()
        }
        var result: Set?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}

/// The keys of a Dictionary of AnyHashable reach Objective-C as the object of the value each
/// holds, as any value of that type would (a String as an NSString, an Int as an NSNumber), and
/// an object comes back as the AnyHashable of the object, which a string or a number gives the
/// representation of its Swift value.
extension AnyHashable: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSObject

    public func _bridgeToObjectiveC() -> NSObject {
        unsafeBitCast(base as AnyObject, to: NSObject.self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSObject, result: inout AnyHashable?) {
        result = AnyHashable(source)
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSObject, result: inout AnyHashable?) -> Bool {
        result = AnyHashable(source)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the empty
    /// string is the value for it, as for String.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSObject?) -> AnyHashable {
        guard let source else {
            return AnyHashable(String())
        }
        return AnyHashable(source)
    }
}
