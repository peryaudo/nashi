// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The notification as a value, https://developer.apple.com/documentation/foundation/notification,
// its conversion to NSNotification and back, and what an NSNotification is inside AnyHashable.
// Adapted from swiftlang/swift, tag swift-5.4-RELEASE: the structure Notification and the extension
// of NSNotification in `stdlib/public/Darwin/Foundation/Notification.swift`. Changed by Nashi: the
// value keeps the object it was converted from until a field is assigned; the hash takes the keys of
// the dictionary as a set; two objects are compared by `isSameObject`
// (Sources/Foundation/Notification/ObjectIdentity.swift). The members of _ObjectiveCBridgeable have
// no page, and their names and types are those of the same file. What the simulator answers, which
// agrees with it, is in docs/spec/Foundation/NotificationCenter.md ("Observed").

public struct Notification: ReferenceConvertible, Equatable, Hashable {
    public typealias ReferenceType = NSNotification

    public typealias Name = NSNotification.Name

    public var name: Name {
        didSet { reference = nil }
    }

    public var object: Any? {
        didSet { reference = nil }
    }

    public var userInfo: [AnyHashable: Any]? {
        didSet { reference = nil }
    }

    /// The object this value was converted from, until a field is assigned. Only
    /// `NotificationCenter.post(_:)` reads it: Objective-C hands that method an object, and the
    /// observers receive that object and no copy of it.
    internal var reference: NSNotification?

    public init(name: Name, object: Any? = nil, userInfo: [AnyHashable: Any]? = nil) {
        self.name = name
        self.object = object
        self.userInfo = userInfo
    }

    /// The name and the keys of the dictionary, whatever their order.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(Set((userInfo ?? [:]).keys))
    }

    public var description: String {
        "name = \(name.rawValue), object = \(String(describing: object)), userInfo = \(String(describing: userInfo))"
    }

    public var debugDescription: String { description }

    /// Equal names, the same object or none on both sides, and no dictionary on both sides or
    /// two dictionaries with which the two notifications are equal as objects.
    public static func == (lhs: Notification, rhs: Notification) -> Bool {
        guard lhs.name.rawValue == rhs.name.rawValue,
              isSameObject(lhs.object.map { $0 as AnyObject }, rhs.object.map { $0 as AnyObject }) else {
            return false
        }
        switch (lhs.userInfo, rhs.userInfo) {
        case (nil, nil): return true
        case (_?, _?): return lhs._bridgeToObjectiveC().isEqual(rhs._bridgeToObjectiveC())
        default: return false
        }
    }
}

extension Notification: CustomReflectable {
    public var customMirror: Mirror {
        var children: [(label: String?, value: Any)] = [("name", name.rawValue)]
        if let object {
            children.append(("object", object))
        }
        if let userInfo {
            children.append(("userInfo", userInfo))
        }
        return Mirror(self, children: children, displayStyle: .class)
    }
}

extension Notification: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSNotification {
        NSNotification(name: name, object: object, userInfo: userInfo)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNotification, result: inout Notification?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }

    /// Every NSNotification is a Notification, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNotification, result: inout Notification?) -> Bool {
        result = _unconditionallyBridgeFromObjectiveC(source)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the value
    /// for it has the empty name and nothing else.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNotification?) -> Notification {
        guard let source else {
            return Notification(name: Name(rawValue: ""))
        }
        var value = Notification(name: source.name, object: source.object, userInfo: source.userInfo)
        value.reference = source
        return value
    }
}

extension NSNotification: _HasCustomAnyHashableRepresentation {
    /// A notification as a key is the value it converts to. Not a method of Objective-C: the
    /// conversion to an object would otherwise call it again.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as Notification)
    }
}
