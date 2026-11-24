// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_temperature_fahrenheit(_ r: Recorder) {
    let fahrenheit = Measurement(value: 300, unit: UnitTemperature.kelvin).converted(to: .fahrenheit)
    r.record("value", fahrenheit.value)
    r.record("symbol", fahrenheit.unit.symbol)
}
