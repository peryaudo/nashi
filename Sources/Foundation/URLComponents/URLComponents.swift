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
open class NSURLComponents: NSObject, NSCopying, SharedInstanceInitializable {
    internal let components: URLComponents

    /// Usable from inline so that a subclass in another module inherits `init()`. Not inlined:
    /// inlined into its allocating entry, the compiler sends `super.init()` past the dynamic
    /// class instead of `NSURLComponents`, which recurses for a subclass of another module.
    @usableFromInline @inline(never)
    internal init(components: URLComponents) {
        self.components = components
        super.init()
    }

    /// The oracle answers an object of a subclass (`NSURLComponents_init_type`); a subclass of
    /// the program's own gets an object of its class.
    public override convenience init() {
        if Self.self == NSURLComponents.self {
            self.init(shared: unsafeDowncast(_NSSwiftURLComponents(components: URLComponents()), to: Self.self))
        } else {
            self.init(components: URLComponents())
        }
    }

    /// Reached only by an object of a program's own subclass, whose copy the oracle answers with
    /// an object that is not an `NSURLComponents` (`NSURLComponents_subclass_copy_type`).
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSURLComponents.copy(with:)")
    }
}

/// The class of the objects `NSURLComponents()`, a copy and a conversion make
/// (`NSURLComponents_class_name`, `bridge_value_to_object_class`).
@objc(_NSSwiftURLComponents)
internal final class _NSSwiftURLComponents: NSURLComponents {
    override func copy(with zone: NSZone? = nil) -> Any {
        _NSSwiftURLComponents(components: components)
    }
}

@objc(NSURLQueryItem)
open class NSURLQueryItem: NSObject, NSCopying, SharedInstanceInitializable {
    internal let item: URLQueryItem

    /// Usable from inline so that a subclass in another module inherits `init(name:value:)`; not
    /// inlined, as `NSURLComponents.init(components:)`.
    @usableFromInline @inline(never)
    internal init(item: URLQueryItem) {
        self.item = item
        super.init()
    }

    /// The oracle answers an object of a subclass (`NSURLQueryItem_init_class_name`); a subclass
    /// of the program's own gets an object of its class.
    public convenience init(name: String, value: String?) {
        let item = URLQueryItem(name: name, value: value)
        if Self.self == NSURLQueryItem.self {
            self.init(shared: unsafeDowncast(_NSSwiftURLQueryItem(item: item), to: Self.self))
        } else {
            self.init(item: item)
        }
    }

    open var name: String {
        item.name
    }

    open var value: String? {
        item.value
    }

    /// A new object: the oracle's copy is not the receiver (`NSURLQueryItem_copy_identity`).
    open func copy(with zone: NSZone? = nil) -> Any {
        _NSSwiftURLQueryItem(item: item)
    }
}

/// The class of the objects `NSURLQueryItem(name:value:)`, a copy and a conversion make
/// (`NSURLQueryItem_init_class_name`, `URLQueryItem_bridge_to_object`).
@objc(_NSSwiftURLQueryItem)
internal final class _NSSwiftURLQueryItem: NSURLQueryItem {}

extension URLComponents: ReferenceConvertible {
    public typealias ReferenceType = NSURLComponents

    public func _bridgeToObjectiveC() -> NSURLComponents {
        _NSSwiftURLComponents(components: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLComponents, result: inout URLComponents?) {
        result = source.components
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLComponents, result: inout URLComponents?) -> Bool {
        result = source.components
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLComponents?) -> URLComponents {
        source?.components ?? URLComponents()
    }
}

extension URLQueryItem: ReferenceConvertible {
    public typealias ReferenceType = NSURLQueryItem

    public func _bridgeToObjectiveC() -> NSURLQueryItem {
        _NSSwiftURLQueryItem(item: self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLQueryItem, result: inout URLQueryItem?) {
        result = source.item
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLQueryItem, result: inout URLQueryItem?) -> Bool {
        result = source.item
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLQueryItem?) -> URLQueryItem {
        guard let source else {
            fatalError("URLQueryItem._unconditionallyBridgeFromObjectiveC(_:): the object must not be nil")
        }
        return source.item
    }
}
