// SPDX-License-Identifier: Apache-2.0
// Whether NSMeasurement's hash depends on the unit: one amount with unequal and with equal units.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_units(_ r: Recorder) {
    let doubled = UnitLength(symbol: "m", converter: UnitConverterLinear(coefficient: 2))
    let pairs: [(String, Unit, Unit)] = [
        ("metersFeet", UnitLength.meters, UnitLength.feet),
        ("metersKilograms", UnitLength.meters, UnitMass.kilograms),
        ("otherConverter", UnitLength.meters, doubled),
        ("plainSymbols", Unit(symbol: "goal"), Unit(symbol: "point")),
        ("otherClass", Unit(symbol: "m"), UnitLength.meters),
        ("equalUnits", Unit(symbol: "goal"), Unit(symbol: "goal")),
    ]
    let amounts: [(String, Double)] = [("zero", 0.0), ("three", 3.0)]
    for (label, leftUnit, rightUnit) in pairs {
        for (amountLabel, amount) in amounts {
            let left = NSMeasurement(doubleValue: amount, unit: leftUnit)
            let right = NSMeasurement(doubleValue: amount, unit: rightUnit)
            r.record(label + "." + amountLabel + ".equal", left.isEqual(right))
            r.record(label + "." + amountLabel + ".sameHash", left.hash == right.hash)
        }
    }
    let kilometer = NSMeasurement(doubleValue: 1, unit: UnitLength.kilometers)
    let meters = NSMeasurement(doubleValue: 1000, unit: UnitLength.meters)
    r.record("sameLength.equal", kilometer.isEqual(meters))
    r.record("sameLength.sameHash", kilometer.hash == meters.hash)
}
