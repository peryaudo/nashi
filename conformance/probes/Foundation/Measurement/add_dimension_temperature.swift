// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_dimension_temperature(_ r: Recorder) {
    let sum = Measurement(value: 10, unit: UnitTemperature.celsius) + Measurement(value: 20, unit: UnitTemperature.kelvin)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
