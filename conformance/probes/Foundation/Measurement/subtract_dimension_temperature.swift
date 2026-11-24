// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_dimension_temperature(_ r: Recorder) {
    let difference = Measurement(value: 30, unit: UnitTemperature.celsius) - Measurement(value: 10, unit: UnitTemperature.kelvin)
    r.record("value", difference.value)
    r.record("symbol", difference.unit.symbol)
}
