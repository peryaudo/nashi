// SPDX-License-Identifier: Apache-2.0
// Whether NSMeasurement's hash depends on the unit: one amount with unequal and with equal units.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_units_twin(_ r: Recorder) {
    let shifted = UnitTemperature(symbol: "K", converter: UnitConverterLinear(coefficient: 1, constant: 4))
    let pairs: [(String, Unit, Unit)] = [
        ("secondsMinutes", UnitDuration.seconds, UnitDuration.minutes),
        ("celsiusSeconds", UnitTemperature.celsius, UnitDuration.seconds),
        ("otherConverter", UnitTemperature.kelvin, shifted),
        ("plainSymbols", Unit(symbol: "lap"), Unit(symbol: "step")),
        ("equalUnits", Unit(symbol: "lap"), Unit(symbol: "lap")),
    ]
    for (label, leftUnit, rightUnit) in pairs {
        let left = NSMeasurement(doubleValue: 12.5, unit: leftUnit)
        let right = NSMeasurement(doubleValue: 12.5, unit: rightUnit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
