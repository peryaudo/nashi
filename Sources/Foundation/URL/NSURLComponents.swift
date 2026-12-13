// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSURL.md Q4 and swift-foundation's URLComponents.swift
// and URLComponents_ObjC.swift (the reference holds a snapshot of the value).

import FoundationEssentials
import ObjectiveC

@objc(NSURLComponents)
open class NSURLComponents: NSObject, NSCopying {
    fileprivate let components: URLComponents

    fileprivate init(components: URLComponents) {
        self.components = components
        super.init()
    }

    public override init() {
        components = URLComponents()
        super.init()
    }

    internal convenience init?(string: String) {
        guard let parsed = URLComponents(string: string) else { return nil }
        self.init(components: parsed)
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSURLComponents else { return false }
        return components == other.components
    }

    open override var hash: Int { components.hashValue }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        NSURLComponents(components: components)
    }
}

extension URLComponents: ReferenceConvertible {
    public typealias ReferenceType = NSURLComponents

    public func _bridgeToObjectiveC() -> NSURLComponents {
        NSURLComponents(components: self)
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

extension NSURLComponents: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(components)
    }
}
