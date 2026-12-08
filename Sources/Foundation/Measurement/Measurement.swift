// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/measurement and its member pages
// (docs/spec/Foundation/Measurement.md). The requirements of _ObjectiveCBridgeable have no page:
// their names and types are those of the Foundation overlay as Apple published it
// (swiftlang/swift, swift-5.4-RELEASE, stdlib/public/Darwin/Foundation/Measurement.swift).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public struct Measurement<UnitType: Unit> {
    public var unit: UnitType {
        nashiUnimplemented("Measurement.unit")
    }

    public var value: Double {
        get { nashiUnimplemented("Measurement.value") }
        set { nashiUnimplemented("Measurement.value") }
    }

    public init(value: Double, unit: UnitType) {
        nashiUnimplemented("Measurement.init(value:unit:)")
    }
}

extension Measurement where UnitType: Dimension {
    public func converted(to otherUnit: UnitType) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.converted(to:)")
    }

    public mutating func convert(to otherUnit: UnitType) {
        nashiUnimplemented("Measurement.convert(to:)")
    }

    public static func + (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.+(_:_:)")
    }

    public static func - (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.-(_:_:)")
    }
}

extension Measurement {
    public static func + (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.+(_:_:)")
    }

    public static func - (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.-(_:_:)")
    }

    public static func * (lhs: Measurement<UnitType>, rhs: Double) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.*(_:_:)")
    }

    public static func * (lhs: Double, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement.*(_:_:)")
    }

    public static func / (lhs: Measurement<UnitType>, rhs: Double) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement./(_:_:)")
    }

    public static func / (lhs: Double, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        nashiUnimplemented("Measurement./(_:_:)")
    }

    public static func == <LeftHandSideType, RightHandSideType>(lhs: Measurement<LeftHandSideType>, rhs: Measurement<RightHandSideType>) -> Bool {
        nashiUnimplemented("Measurement.==(_:_:)")
    }

    public static func < <LeftHandSideType, RightHandSideType>(lhs: Measurement<LeftHandSideType>, rhs: Measurement<RightHandSideType>) -> Bool {
        nashiUnimplemented("Measurement.<(_:_:)")
    }
}

extension Measurement: Equatable, Comparable {}

extension Measurement: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("Measurement.hash(into:)")
    }
}

extension Measurement: Sendable {}

extension Measurement: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public var description: String {
        nashiUnimplemented("Measurement.description")
    }

    public var debugDescription: String {
        nashiUnimplemented("Measurement.debugDescription")
    }

    public var customMirror: Mirror {
        nashiUnimplemented("Measurement.customMirror")
    }
}

extension Measurement: Codable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("Measurement.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("Measurement.encode(to:)")
    }
}

extension Measurement: ReferenceConvertible {
    public typealias ReferenceType = NSMeasurement
}

extension Measurement: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSMeasurement

    public func _bridgeToObjectiveC() -> NSMeasurement {
        nashiUnimplemented("Measurement._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSMeasurement, result: inout Measurement?) {
        nashiUnimplemented("Measurement._forceBridgeFromObjectiveC(_:result:)")
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSMeasurement, result: inout Measurement?) -> Bool {
        nashiUnimplemented("Measurement._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSMeasurement?) -> Measurement {
        nashiUnimplemented("Measurement._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
