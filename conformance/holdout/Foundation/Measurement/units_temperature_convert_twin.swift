// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_temperature_convert_twin(_ r: Recorder) {
    let units: [(String, UnitTemperature)] = [
        ("kelvin", UnitTemperature.kelvin),
        ("celsius", UnitTemperature.celsius),
        ("fahrenheit", UnitTemperature.fahrenheit),
    ]
    for (name, unit) in units {
        r.record(name + ".toBase", bits(Measurement(value: 7.5, unit: unit).converted(to: UnitTemperature.kelvin).value))
        r.record(name + ".fromBase", bits(Measurement(value: 12345, unit: UnitTemperature.kelvin).converted(to: unit).value))
    }
}
