// SPDX-License-Identifier: Apache-2.0
// What `UUID` has in Apple's Foundation and swift-foundation leaves to the framework build
// (docs/spec/Foundation/UUID.md): https://developer.apple.com/documentation/foundation/uuid
// (the conformance to `ReferenceConvertible`) and the four requirements of
// `_ObjectiveCBridgeable` as
// https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/UUID.swift
// declares them.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension UUID: ReferenceConvertible {
    public typealias ReferenceType = NSUUID

    public func _bridgeToObjectiveC() -> NSUUID {
        nashiUnimplemented("UUID._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSUUID, result: inout UUID?) {
        nashiUnimplemented("UUID._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSUUID, result: inout UUID?) -> Bool {
        nashiUnimplemented("UUID._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSUUID?) -> UUID {
        nashiUnimplemented("UUID._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
