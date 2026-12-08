// SPDX-License-Identifier: Apache-2.0
// The reference types of URLComponents and URLQueryItem and the conversion between each value
// and its object, declared from
// https://developer.apple.com/documentation/foundation/nsurlcomponents,
// https://developer.apple.com/documentation/foundation/nsurlqueryitem and its member pages,
// https://developer.apple.com/documentation/foundation/nscopying/copy(with:) and
// https://developer.apple.com/documentation/foundation/referenceconvertible
// (docs/spec/Foundation/URLComponents.md, "On the target"). The two structures themselves are
// swift-foundation's (Sources/Foundation/ValueTypes). The members of _ObjectiveCBridgeable have
// no page: their names and types are those of swift-foundation
// (Sources/FoundationEssentials/URL/URLComponents.swift, the part built for Apple's framework).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSURLComponents)
open class NSURLComponents: NSObject, NSCopying {
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSURLComponents.copy(with:)")
    }
}

@objc(NSURLQueryItem)
open class NSURLQueryItem: NSObject, NSCopying {
    public init(name: String, value: String?) {
        nashiUnimplemented("NSURLQueryItem.init(name:value:)")
    }

    open var name: String {
        nashiUnimplemented("NSURLQueryItem.name")
    }

    open var value: String? {
        nashiUnimplemented("NSURLQueryItem.value")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSURLQueryItem.copy(with:)")
    }
}

extension URLComponents: ReferenceConvertible {
    public typealias ReferenceType = NSURLComponents

    public func _bridgeToObjectiveC() -> NSURLComponents {
        nashiUnimplemented("URLComponents._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLComponents, result: inout URLComponents?) {
        nashiUnimplemented("URLComponents._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLComponents, result: inout URLComponents?) -> Bool {
        nashiUnimplemented("URLComponents._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLComponents?) -> URLComponents {
        nashiUnimplemented("URLComponents._unconditionallyBridgeFromObjectiveC(_:)")
    }
}

extension URLQueryItem: ReferenceConvertible {
    public typealias ReferenceType = NSURLQueryItem

    public func _bridgeToObjectiveC() -> NSURLQueryItem {
        nashiUnimplemented("URLQueryItem._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLQueryItem, result: inout URLQueryItem?) {
        nashiUnimplemented("URLQueryItem._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLQueryItem, result: inout URLQueryItem?) -> Bool {
        nashiUnimplemented("URLQueryItem._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLQueryItem?) -> URLQueryItem {
        nashiUnimplemented("URLQueryItem._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
