// SPDX-License-Identifier: Apache-2.0
// isEqual of distinct NSMeasurements of one signed infinity across different units.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_isequal_infinity_units(_ r: Recorder) {
    let units: [(String, Unit, Unit)] = [
        ("metersMeters", UnitLength.meters, UnitLength.meters),
        ("metersKilometers", UnitLength.meters, UnitLength.kilometers),
        ("metersKilograms", UnitLength.meters, UnitMass.kilograms),
        ("plainSymbols", Unit(symbol: "pts"), Unit(symbol: "laps")),
    ]
    for (name, leftUnit, rightUnit) in units {
        for (sign, value) in [("positive", Double.infinity), ("negative", -Double.infinity)] {
            let left = NSMeasurement(doubleValue: value, unit: leftUnit)
            let right = NSMeasurement(doubleValue: value, unit: rightUnit)
            r.record(name + "." + sign + ".leftFirst", left.isEqual(right))
            r.record(name + "." + sign + ".rightFirst", right.isEqual(left))
        }
    }
}
