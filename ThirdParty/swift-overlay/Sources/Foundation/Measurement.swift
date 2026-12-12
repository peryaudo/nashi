// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The structure Measurement (https://developer.apple.com/documentation/foundation/measurement and
// its member pages). Adapted from swiftlang/swift, tag swift-5.4-RELEASE: the structure, its
// conversion, operators, comparisons, hash, descriptions, coding and bridging in
// `stdlib/public/Darwin/Foundation/Measurement.swift`. Changed by Nashi: the steps two operators or
// two comparisons share are functions of their own; a decoded unit is made by the initializer of its
// class (Units.swift); and the process ends with a message of Nashi's where a precondition fails. The
// units and the class NSMeasurement are below Sources/Foundation/Measurement. What the oracle
// observed is in docs/spec/Foundation/Measurement.md, whose items are named here.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public struct Measurement<UnitType: Unit> {
    public let unit: UnitType

    public var value: Double

    public init(value: Double, unit: UnitType) {
        self.value = value
        self.unit = unit
    }
}

/// The amount of `value` in `unit` in the base unit of the unit's class, when `unit` is a
/// dimension.
private func baseAmount(_ value: Double, in unit: Unit) -> (amount: Double, base: Dimension)? {
    guard let dimension = unit as? Dimension else {
        return nil
    }
    return (dimension.converter.baseUnitValue(fromValue: value), type(of: dimension).baseDimension)
}

/// The two amounts in their common base unit, when both units are dimensions whose classes
/// have equal base units.
private func commonBaseAmounts(_ lhs: Double, _ lhsUnit: Unit, _ rhs: Double, _ rhsUnit: Unit) -> (Double, Double)? {
    guard let left = baseAmount(lhs, in: lhsUnit), let right = baseAmount(rhs, in: rhsUnit),
          left.base.isEqual(right.base) else {
        return nil
    }
    return (left.amount, right.amount)
}

extension Measurement where UnitType: Dimension {
    public func converted(to otherUnit: UnitType) -> Measurement<UnitType> {
        if unit.isEqual(otherUnit) {
            return Measurement(value: value, unit: otherUnit)
        }
        let inBase = unit.converter.baseUnitValue(fromValue: value)
        if otherUnit.isEqual(type(of: unit).baseDimension) {
            return Measurement(value: inBase, unit: otherUnit)
        }
        return Measurement(value: otherUnit.converter.value(fromBaseUnitValue: inBase), unit: otherUnit)
    }

    public mutating func convert(to otherUnit: UnitType) {
        self = converted(to: otherUnit)
    }

    public static func + (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        if lhs.unit.isEqual(rhs.unit) {
            return Measurement(value: lhs.value + rhs.value, unit: lhs.unit)
        }
        return inBaseUnit(lhs, rhs, +)
    }

    public static func - (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        if lhs.unit == rhs.unit {
            return Measurement(value: lhs.value - rhs.value, unit: lhs.unit)
        }
        return inBaseUnit(lhs, rhs, -)
    }

    /// `combine` of the two amounts in the base unit of the left unit's class, in that unit.
    private static func inBaseUnit(_ lhs: Measurement<UnitType>, _ rhs: Measurement<UnitType>,
                                   _ combine: (Double, Double) -> Double) -> Measurement<UnitType> {
        let base = type(of: lhs.unit).baseUnit()
        let left = lhs.unit.converter.baseUnitValue(fromValue: lhs.value)
        let right = rhs.unit.converter.baseUnitValue(fromValue: rhs.value)
        return Measurement(value: combine(left, right), unit: base)
    }
}

extension Measurement {
    /// [-U] requires equal units, and the overlay stops the process without them.
    public static func + (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        guard lhs.unit.isEqual(rhs.unit) else {
            fatalError("Measurement.+(_:_:): the two units must be equal")
        }
        return Measurement(value: lhs.value + rhs.value, unit: lhs.unit)
    }

    public static func - (lhs: Measurement<UnitType>, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        guard lhs.unit.isEqual(rhs.unit) else {
            fatalError("Measurement.-(_:_:): the two units must be equal")
        }
        return Measurement(value: lhs.value - rhs.value, unit: lhs.unit)
    }

    public static func * (lhs: Measurement<UnitType>, rhs: Double) -> Measurement<UnitType> {
        Measurement(value: lhs.value * rhs, unit: lhs.unit)
    }

    public static func * (lhs: Double, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        Measurement(value: lhs * rhs.value, unit: rhs.unit)
    }

    public static func / (lhs: Measurement<UnitType>, rhs: Double) -> Measurement<UnitType> {
        Measurement(value: lhs.value / rhs, unit: lhs.unit)
    }

    public static func / (lhs: Double, rhs: Measurement<UnitType>) -> Measurement<UnitType> {
        Measurement(value: lhs / rhs.value, unit: rhs.unit)
    }

    public static func == <LeftHandSideType, RightHandSideType>(lhs: Measurement<LeftHandSideType>, rhs: Measurement<RightHandSideType>) -> Bool {
        if lhs.unit.isEqual(rhs.unit) {
            return lhs.value == rhs.value
        }
        guard let (left, right) = commonBaseAmounts(lhs.value, lhs.unit, rhs.value, rhs.unit) else {
            return false
        }
        return left == right
    }

    /// [<] leaves pairs that cannot be compared without an answer; the overlay stops the process.
    public static func < <LeftHandSideType, RightHandSideType>(lhs: Measurement<LeftHandSideType>, rhs: Measurement<RightHandSideType>) -> Bool {
        if lhs.unit.isEqual(rhs.unit) {
            return lhs.value < rhs.value
        }
        guard let (left, right) = commonBaseAmounts(lhs.value, lhs.unit, rhs.value, rhs.unit) else {
            fatalError("Measurement.<(_:_:): the two units must be equal or of one dimension")
        }
        return left < right
    }
}

extension Measurement: Equatable, Comparable {}

extension Measurement: Hashable {
    /// A dimension's measurement is its amount in the base unit, so that equal ones hash alike.
    public func hash(into hasher: inout Hasher) {
        if let dimension = unit as? Dimension {
            hasher.combine(dimension.converter.baseUnitValue(fromValue: value))
        } else {
            hasher.combine(unit)
            hasher.combine(value)
        }
    }
}

extension Measurement: Sendable {}

extension Measurement: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public var description: String {
        "\(value) \(unit.symbol)"
    }

    public var debugDescription: String {
        description
    }

    public var customMirror: Mirror {
        Mirror(self, children: ["value": value, "unit": unit.symbol], displayStyle: .struct)
    }
}

extension Measurement: Codable {
    private enum CodingKeys: Int, CodingKey {
        case value
        case unit
    }

    private enum UnitCodingKeys: Int, CodingKey {
        case symbol
        case converter
    }

    private enum LinearConverterCodingKeys: Int, CodingKey {
        case coefficient
        case constant
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let value = try container.decode(Double.self, forKey: .value)
        let unitContainer = try container.nestedContainer(keyedBy: UnitCodingKeys.self, forKey: .unit)
        let symbol = try unitContainer.decode(String.self, forKey: .symbol)
        let unit: UnitType
        if let dimensionType = UnitType.self as? Dimension.Type {
            let converterContainer = try unitContainer.nestedContainer(keyedBy: LinearConverterCodingKeys.self, forKey: .converter)
            let coefficient = try converterContainer.decode(Double.self, forKey: .coefficient)
            let constant = try converterContainer.decode(Double.self, forKey: .constant)
            let converter = UnitConverterLinear(coefficient: coefficient, constant: constant)
            unit = Dimension.make(dimensionType, symbol: symbol, converter: converter) as! UnitType
        } else {
            unit = Unit.make(UnitType.self, symbol: symbol)
        }
        self.init(value: value, unit: unit)
    }

    /// Only a linear converter can be written; the overlay stops the process for any other.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(value, forKey: .value)
        var unitContainer = container.nestedContainer(keyedBy: UnitCodingKeys.self, forKey: .unit)
        try unitContainer.encode(unit.symbol, forKey: .symbol)
        guard UnitType.self is Dimension.Type else {
            return
        }
        guard let converter = (unit as? Dimension)?.converter as? UnitConverterLinear else {
            fatalError("Measurement.encode(to:): only a dimension with a UnitConverterLinear can be encoded")
        }
        var converterContainer = unitContainer.nestedContainer(keyedBy: LinearConverterCodingKeys.self, forKey: .converter)
        try converterContainer.encode(converter.coefficient, forKey: .coefficient)
        try converterContainer.encode(converter.constant, forKey: .constant)
    }
}

extension Measurement: ReferenceConvertible {
    public typealias ReferenceType = NSMeasurement
}

extension Measurement: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSMeasurement

    public func _bridgeToObjectiveC() -> NSMeasurement {
        NSMeasurement(doubleValue: value, unit: unit)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSMeasurement, result: inout Measurement?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            fatalError("Measurement._forceBridgeFromObjectiveC(_:result:): the unit is not a \(UnitType.self)")
        }
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSMeasurement, result: inout Measurement?) -> Bool {
        guard let unit = source.unit as? UnitType else {
            result = nil
            return false
        }
        result = Measurement(value: source.doubleValue, unit: unit)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; no
    /// measurement stands for that, so the process stops.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSMeasurement?) -> Measurement {
        guard let source else {
            fatalError("Measurement._unconditionallyBridgeFromObjectiveC(_:): the measurement is nil")
        }
        var result: Measurement?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
