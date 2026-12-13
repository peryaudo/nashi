// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_temperature_pairwise(_ r: Recorder) {
    let pairs: [(String, Double, UnitTemperature, UnitTemperature)] = [
        ("minus40CToF", -40, UnitTemperature.celsius, UnitTemperature.fahrenheit),
        ("zeroFToC", 0, UnitTemperature.fahrenheit, UnitTemperature.celsius),
        ("bodyFToC", 98.6, UnitTemperature.fahrenheit, UnitTemperature.celsius),
        ("zeroCToF", 0, UnitTemperature.celsius, UnitTemperature.fahrenheit),
        ("boilCToF", 100, UnitTemperature.celsius, UnitTemperature.fahrenheit),
    ]
    for (name, value, from, to) in pairs {
        r.record(name, bits(Measurement(value: value, unit: from).converted(to: to).value))
    }
}
