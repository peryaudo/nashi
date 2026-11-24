// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_mixed_temperature(_ r: Recorder) {
    let celsius = Measurement(value: 0, unit: UnitTemperature.celsius)
    let kelvin = Measurement(value: 270, unit: UnitTemperature.kelvin)
    r.record("kelvinLess", kelvin < celsius)
    r.record("celsiusLess", celsius < kelvin)
    r.record("celsiusGreaterOrEqual", celsius >= kelvin)
}
