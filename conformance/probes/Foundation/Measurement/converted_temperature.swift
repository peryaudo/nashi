// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_temperature(_ r: Recorder) {
    let kelvin = Measurement(value: 100, unit: UnitTemperature.celsius).converted(to: .kelvin)
    r.record("value", kelvin.value)
    r.record("symbol", kelvin.unit.symbol)
}
