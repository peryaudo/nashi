// SPDX-License-Identifier: Apache-2.0
// ReferenceConvertible and its bridge witnesses follow swift-foundation URL.swift
// (docs/spec/Foundation/NSURL.md [SF], S1-S2, B1-B12).

import FoundationEssentials

extension URL: ReferenceConvertible {
    public typealias ReferenceType = NSURL

    public func _bridgeToObjectiveC() -> NSURL {
        referenceObject { NSURL(value: $0) }
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURL, result: inout URL?) {
        result = source.bridgedValue
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURL, result: inout URL?) -> Bool {
        result = source.bridgedValue
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURL?) -> URL {
        source!.bridgedValue
    }
}

extension NSURL: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(bridgedValue)
    }
}
