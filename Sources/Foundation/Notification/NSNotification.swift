// SPDX-License-Identifier: Apache-2.0
// The notification as an object, declared from
// https://developer.apple.com/documentation/foundation/nsnotification,
// https://developer.apple.com/documentation/foundation/referenceconvertible and the pages of
// their members (docs/spec/Foundation/NotificationCenter.md). The selectors are those of the
// Objective-C side of the same pages; a member whose signature names a dictionary has none yet,
// since the type converts to no Objective-C class, and the initializer that Objective-C spells
// as a class method has none because an initializer cannot carry such a selector. The value
// Notification, its conversion to this class and back, and the AnyHashable representation of the
// class are in ThirdParty/swift-overlay/Sources/Foundation/Notification.swift.

import ObjectiveC
import FoundationEssentials

public protocol ReferenceConvertible: CustomDebugStringConvertible, CustomStringConvertible, Hashable, _ObjectiveCBridgeable {
    associatedtype ReferenceType: NSObject, NSCopying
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

    // Key spelling and order: Foundation/NSCoding, y10_archive_notification and y10a_calls_notification.
    public required convenience init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.name") else { return nil }
        self.init(name: Name(name as String), object: coder.decodeObject(forKey: "NS.object"),
                  userInfo: coder.decodeObject(forKey: "NS.userinfo") as? [AnyHashable: Any])
    }

    open func encode(with coder: NSCoder) {
        coder.encode(name.rawValue, forKey: "NS.name")
        coder.encode(object, forKey: "NS.object")
        coder.encode(userInfo, forKey: "NS.userinfo")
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
