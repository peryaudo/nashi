// SPDX-License-Identifier: Apache-2.0
// The notification as a value and as an object, declared from
// https://developer.apple.com/documentation/foundation/notification,
// https://developer.apple.com/documentation/foundation/nsnotification,
// https://developer.apple.com/documentation/foundation/referenceconvertible and the pages of
// their members (docs/spec/Foundation/NotificationCenter.md). The selectors are those of the
// Objective-C side of the same pages; a member whose signature names a dictionary has none yet,
// since the type converts to no Objective-C class, and the initializer that Objective-C spells
// as a class method has none because an initializer cannot carry such a selector. The members
// of _ObjectiveCBridgeable have no page: their names and types are those of the Foundation
// overlay as Apple published it (swiftlang/swift, swift-5.4-RELEASE,
// stdlib/public/Darwin/Foundation/Notification.swift), which is also where the equality, the
// hash, the description, the mirror, the conversions and the AnyHashable representation of the
// class are stated; the simulator agrees with it (the memo's "Observed").

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public protocol ReferenceConvertible: CustomDebugStringConvertible, CustomStringConvertible, Hashable, _ObjectiveCBridgeable {
    associatedtype ReferenceType: NSObject, NSCopying
}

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

@objc(NSNotification)
open class NSNotification: NSObject, NSCopying, NSCoding {
    private let storedName: NSNotification.Name
    private let storedObject: AnyObject?
    private let storedUserInfo: [AnyHashable: Any]?

    /// The object is kept as the object it converts to, once, so that every reader of `object`
    /// finds the same one.
    public init(name: NSNotification.Name, object: Any?, userInfo: [AnyHashable: Any]? = nil) {
        storedName = name
        storedObject = object.map { $0 as AnyObject }
        storedUserInfo = userInfo
        super.init()
    }

    public convenience init(name aName: NSNotification.Name, object anObject: Any?) {
        self.init(name: aName, object: anObject, userInfo: nil)
    }

    @objc
    open var name: NSNotification.Name { storedName }

    @objc
    open var object: Any? { storedObject }

    open var userInfo: [AnyHashable: Any]? { storedUserInfo }

    /// A notification cannot change, so it is its own copy.
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    /// Equal to another notification of the same name, object and dictionary: the names as
    /// strings are as objects, the objects by identity, and the dictionaries entry by entry
    /// with `isEqual(_:)` of the values. No dictionary is not an empty one.
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSNotification else {
            return false
        }
        if other === self {
            return true
        }
        guard isSameName(name.rawValue, other.name.rawValue),
              isSameObject(self.object.map { $0 as AnyObject }, other.object.map { $0 as AnyObject }) else {
            return false
        }
        switch (userInfo, other.userInfo) {
        case (nil, nil): return true
        case (let mine?, let theirs?):
            return mine.count == theirs.count && mine.allSatisfy { key, value in
                theirs[key].map { (value as AnyObject).isEqual($0 as AnyObject) } ?? false
            }
        default: return false
        }
    }

    /// Made of the name alone, so that notifications that are equal have one hash.
    open override var hash: Int {
        var hasher = Hasher()
        for unit in name.rawValue.utf16 {
            hasher.combine(unit)
        }
        return hasher.finalize()
    }
}

extension NSNotification {
    public typealias Name = __NSNotificationName
}

extension NSNotification: _HasCustomAnyHashableRepresentation {
    /// A notification as a key is the value it converts to. Not a method of Objective-C: the
    /// conversion to an object would otherwise call it again.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as Notification)
    }
}

/// The text of `description`, which NotificationSupport.m answers with: the class under the
/// name iOS gives it, the address, and between braces the name, the object if there is one and
/// the dictionary if there is one. An instance of a subclass is described as the root class
/// describes it.
@_cdecl("_NashiNotificationDescription")
internal func describe(notification: NSNotification) -> NSString {
    guard type(of: notification) == NSNotification.self else {
        return describe(notification)
    }
    func text(_ value: Any) -> String {
        (value as? String) ?? String(describing: value as AnyObject)
    }
    var fields = ["name = \(notification.name.rawValue)"]
    if let object = notification.object {
        fields.append("object = \(text(object))")
    }
    if let userInfo = notification.userInfo {
        let entries = userInfo.map { "    \(text($0.key.base)) = \(text($0.value));\n" }
        fields.append("userInfo = {\n\(entries.joined())}")
    }
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(notification).toOpaque()), radix: 16)
    return "NSConcreteNotification 0x\(address) {\(fields.joined(separator: "; "))}"._bridgeToObjectiveC()
}
