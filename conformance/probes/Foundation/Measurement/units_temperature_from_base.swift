// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_temperature_from_base(_ r: Recorder) {
    let units: [(String, UnitTemperature)] = [
        ("kelvin", UnitTemperature.kelvin),
        ("celsius", UnitTemperature.celsius),
        ("fahrenheit", UnitTemperature.fahrenheit),
    ]
    for (name, unit) in units {
        r.record(name, bits(Measurement(value: 1000, unit: UnitTemperature.kelvin).converted(to: unit).value))
    }
}
