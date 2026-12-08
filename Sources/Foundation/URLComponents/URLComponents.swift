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

@objc(NSURLComponents)
open class NSURLComponents: NSObject, NSCopying, SharedInstanceInitializable {
    internal let components: URLComponents

    /// Usable from inline so that a subclass in another module inherits `init()`.
    @usableFromInline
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

    open func copy(with zone: NSZone? = nil) -> Any {
        _NSSwiftURLComponents(components: components)
    }
}

/// The class of the objects `NSURLComponents()`, a copy and a conversion make.
internal final class _NSSwiftURLComponents: NSURLComponents {}

@objc(NSURLQueryItem)
open class NSURLQueryItem: NSObject, NSCopying {
    internal let item: URLQueryItem

    public init(name: String, value: String?) {
        item = URLQueryItem(name: name, value: value)
        super.init()
    }

    open var name: String {
        item.name
    }

    open var value: String? {
        item.value
    }

    /// A new object: the oracle's copy is not the receiver (`NSURLQueryItem_copy_identity`).
    open func copy(with zone: NSZone? = nil) -> Any {
        NSURLQueryItem(name: item.name, value: item.value)
    }
}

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
        NSURLQueryItem(name: name, value: value)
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
