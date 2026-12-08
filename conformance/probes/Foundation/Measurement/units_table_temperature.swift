// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_table_temperature(_ r: Recorder) {
    let units: [(String, UnitTemperature)] = [
        ("kelvin", UnitTemperature.kelvin),
        ("celsius", UnitTemperature.celsius),
        ("fahrenheit", UnitTemperature.fahrenheit),
    ]
    for (name, unit) in units {
        let linear = unit.converter as? UnitConverterLinear
        r.record(name + ".symbol", unit.symbol)
        r.record(name + ".coefficientBits", linear.map { String($0.coefficient.bitPattern, radix: 16) })
        r.record(name + ".constantBits", linear.map { String($0.constant.bitPattern, radix: 16) })
    }
}
