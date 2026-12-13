// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2024 Apple Inc. and the Swift project authors
// Copyright (c) 2023 - 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from swiftlang/swift-foundation, tag swift-6.4.3-RELEASE:
// Sources/FoundationEssentials/URL/URLComponents.swift (the two bridges) and
// Sources/FoundationEssentials/URL/URLComponents_ObjC.swift (their concrete classes).
// Changed by Nashi to build in Foundation with Nashi's base classes,
// query item storage in the base class and
// description dispatch in NSURLComponents.m. See docs/spec/Foundation/URLComponents.md, T1 and N14.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime
internal import Synchronization

/// The concrete class shared by NSURLComponents.m and the bridge (A27, A28).
@objc(_NSSwiftURLComponents)
internal final class _NSSwiftURLComponents: NSURLComponents {
    private struct Storage: Sendable {
        var components: URLComponents
        var portNumber: NSNumber?

        init(_ components: URLComponents) {
            self.components = components
            portNumber = components.port.map { NSNumber(value: $0) }
        }
    }

    private let lock: Mutex<Storage>

    internal var components: URLComponents {
        get { lock.withLock { $0.components } }
        set { lock.withLock { $0 = Storage(newValue) } }
    }

    // Keep an assigned integer box (A31). Subclass conversion remains open (N15).
    internal var portNumber: NSNumber? {
        get { lock.withLock { $0.portNumber } }
        set {
            if let number = newValue, type(of: number) != NSNumber.self {
                nashiUnimplemented("NSURLComponents.port")
            }
            let port = newValue?.intValue
            let box: NSNumber?
            if let number = newValue, case .integer = number.contents, !number.isBoolean {
                box = number
            } else {
                box = port.map { NSNumber(value: $0) }
            }
            lock.withLock {
                $0.components.port = port
                $0.portNumber = box
            }
        }
    }

    internal func set<Field: Sendable>(_ path: WritableKeyPath<URLComponents, Field>, _ value: Field) {
        lock.withLock { $0.components[keyPath: path] = value }
    }

    internal init(components: URLComponents) {
        lock = Mutex(Storage(components))
        super.init()
    }

    override init() {
        lock = Mutex(Storage(URLComponents()))
        super.init()
    }

    override func isEqual(_ object: Any?) -> Bool {
        if let other = object as? _NSSwiftURLComponents {
            return components == other.components
        } else if let other = object as? NSURLComponents {
            return components == other as URLComponents
        }
        return false
    }

    override var hash: Int {
        components.hashValue
    }

    override func copy(with zone: NSZone? = nil) -> Any {
        _NSSwiftURLComponents(components: components)
    }
}

@_cdecl("_NashiURLComponentsDescription")
internal func urlComponentsDescription(_ object: _NSSwiftURLComponents) -> NSString {
    object.components.description._bridgeToObjectiveC()
}

/// The concrete class selected by NSURLQueryItem.init(name:value:) and the bridge (A27, A28).
@objc(_NSSwiftURLQueryItem)
internal final class _NSSwiftURLQueryItem: NSURLQueryItem {
    override func isEqual(_ object: Any?) -> Bool {
        if let other = object as? _NSSwiftURLQueryItem {
            return item == other.item
        } else if let other = object as? NSURLQueryItem {
            return item == other as URLQueryItem
        }
        return false
    }

    override var hash: Int {
        item.hashValue
    }

    /// Copies of concrete items have distinct identities (A26).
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

    /// The value an object of `_NSSwiftURLComponents` holds. The conversion of an object of a
    /// program's own subclass is not implemented; the spec memo leaves it open (N10).
    private static func value(of source: NSURLComponents, _ member: String) -> URLComponents {
        guard let source = source as? _NSSwiftURLComponents else {
            nashiUnimplemented(member)
        }
        return source.components
    }
}

extension NSURLComponents: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as URLComponents)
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

    /// Read through the accessors so subclass overrides take effect (N13).
    private static func item(of source: NSURLQueryItem) -> URLQueryItem {
        URLQueryItem(name: source.name, value: source.value)
    }
}
