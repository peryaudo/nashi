// SPDX-License-Identifier: Apache-2.0
// The reference types of URLComponents and URLQueryItem and the conversion between each value
// and its object, declared from
// https://developer.apple.com/documentation/foundation/nsurlcomponents,
// https://developer.apple.com/documentation/foundation/nsurlqueryitem and its member pages,
// https://developer.apple.com/documentation/foundation/nscopying/copy(with:) and
// https://developer.apple.com/documentation/foundation/referenceconvertible
// (docs/spec/Foundation/URLComponents.md, "On the target"). The two structures themselves are
// swift-foundation's (Sources/Foundation/ValueTypes). The members of _ObjectiveCBridgeable have
// no page: their names, types and what they do are those of swift-foundation
// (Sources/FoundationEssentials/URL/URLComponents.swift, the part built for Apple's framework),
// as is the name of the subclass `NSURLComponents()` answers with.
//
// An object holds its value: an `NSURLComponents` the structure, an `NSURLQueryItem` the item.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSURLComponents)
open class NSURLComponents: NSObject, NSCopying {
    internal let components: URLComponents

    internal init(components: URLComponents) {
        self.components = components
        super.init()
    }

    /// The oracle answers an object of the class `_NSSwiftURLComponents`, which adds no storage
    /// (`NSURLComponents_class_name`); a subclass of the program's own keeps its class.
    public override init() {
        components = URLComponents()
        super.init()
        if type(of: self) == NSURLComponents.self {
            object_setClass(self, _NSSwiftURLComponents.self)
        }
    }

    /// Reached only by an object of a program's own subclass. The oracle's copy is no object of a
    /// class rooted in `NSObject` (`NSURLComponents_subclass_copy_is_object_kinds`) and, as `Any`,
    /// casts to `AnyObject?` (`NSURLComponents_subclass_copy_any_kinds`); the target answers an
    /// object of a Swift root class (docs/spec/Foundation/URLComponents.md, N9).
    open func copy(with zone: NSZone? = nil) -> Any {
        _NSURLComponentsSubclassCopy()
    }
}

/// The class of the copy of an object of a program's own subclass of `NSURLComponents` (N9): a
/// Swift root class, so no class rooted in `NSObject` and no protocol of Foundation.
internal final class _NSURLComponentsSubclassCopy {}

/// The class of the objects `NSURLComponents()`, a copy and a conversion make
/// (`NSURLComponents_class_name`, `bridge_value_to_object_class`).
@objc(_NSSwiftURLComponents)
internal final class _NSSwiftURLComponents: NSURLComponents {
    override func copy(with zone: NSZone? = nil) -> Any {
        _NSSwiftURLComponents(components: components)
    }
}

@objc(NSURLQueryItem)
open class NSURLQueryItem: NSObject, NSCopying {
    internal let item: URLQueryItem

    internal init(item: URLQueryItem) {
        self.item = item
        super.init()
    }

    /// The oracle answers an object of the class `_NSSwiftURLQueryItem`, which adds no storage
    /// (`NSURLQueryItem_init_class_name`); a subclass of the program's own keeps its class.
    public init(name: String, value: String?) {
        item = URLQueryItem(name: name, value: value)
        super.init()
        if type(of: self) == NSURLQueryItem.self {
            object_setClass(self, _NSSwiftURLQueryItem.self)
        }
    }

    open var name: String {
        item.name
    }

    open var value: String? {
        item.value
    }

    /// Reached only by an object of a program's own subclass, whose copy the oracle answers with
    /// the receiver (`NSURLQueryItem_subclass_copy_type`).
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

/// The class of the objects `NSURLQueryItem(name:value:)`, a copy and a conversion make
/// (`NSURLQueryItem_init_class_name`, `URLQueryItem_bridge_to_object`).
@objc(_NSSwiftURLQueryItem)
internal final class _NSSwiftURLQueryItem: NSURLQueryItem {
    /// A new object: the oracle's copy is not the receiver (`NSURLQueryItem_copy_identity`).
    override func copy(with zone: NSZone? = nil) -> Any {
        _NSSwiftURLQueryItem(item: item)
    }
}

extension URLComponents: ReferenceConvertible {
    public typealias ReferenceType = NSURLComponents

    public func _bridgeToObjectiveC() -> NSURLComponents {
        _NSSwiftURLComponents(components: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLComponents, result: inout URLComponents?) {
        result = value(of: source, "URLComponents._forceBridgeFromObjectiveC")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLComponents, result: inout URLComponents?) -> Bool {
        result = value(of: source, "URLComponents._conditionallyBridgeFromObjectiveC")
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLComponents?) -> URLComponents {
        guard let source else {
            return URLComponents()
        }
        return value(of: source, "URLComponents._unconditionallyBridgeFromObjectiveC")
    }

    /// The value an object of `_NSSwiftURLComponents` holds. An object of a program's own
    /// subclass is not implemented: no golden records its conversion (N10).
    private static func value(of source: NSURLComponents, _ member: String) -> URLComponents {
        guard let source = source as? _NSSwiftURLComponents else {
            nashiUnimplemented(member)
        }
        return source.components
    }
}

extension URLQueryItem: ReferenceConvertible {
    public typealias ReferenceType = NSURLQueryItem

    public func _bridgeToObjectiveC() -> NSURLQueryItem {
        _NSSwiftURLQueryItem(item: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLQueryItem, result: inout URLQueryItem?) {
        result = item(of: source)
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLQueryItem, result: inout URLQueryItem?) -> Bool {
        result = item(of: source)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLQueryItem?) -> URLQueryItem {
        guard let source else {
            fatalError("URLQueryItem._unconditionallyBridgeFromObjectiveC(_:): the object must not be nil")
        }
        return item(of: source)
    }

    /// Read through `name` and `value`, which a program's own subclass may override
    /// (`NSURLQueryItem_subclass_override_convert`).
    private static func item(of source: NSURLQueryItem) -> URLQueryItem {
        URLQueryItem(name: source.name, value: source.value)
    }
}
