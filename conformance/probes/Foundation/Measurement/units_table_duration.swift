// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_table_duration(_ r: Recorder) {
    let units: [(String, UnitDuration)] = [
        ("seconds", UnitDuration.seconds),
        ("minutes", UnitDuration.minutes),
        ("hours", UnitDuration.hours),
    ]
    for (name, unit) in units {
        let linear = unit.converter as? UnitConverterLinear
        r.record(name + ".symbol", unit.symbol)
        r.record(name + ".coefficientBits", linear.map { String($0.coefficient.bitPattern, radix: 16) })
        r.record(name + ".constantBits", linear.map { String($0.constant.bitPattern, radix: 16) })
    }
}
