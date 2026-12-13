// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_units_temperature(_ r: Recorder) {
    let units: [UnitTemperature] = [
        UnitTemperature.kelvin,
        UnitTemperature.celsius,
        UnitTemperature.fahrenheit,
    ]
    r.record("count", units.count)
}
