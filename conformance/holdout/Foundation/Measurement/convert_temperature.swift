// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_convert_temperature(_ r: Recorder) {
    var temperature = Measurement(value: 32, unit: UnitTemperature.fahrenheit)
    temperature.convert(to: .celsius)
    r.record("value", temperature.value)
    r.record("symbol", temperature.unit.symbol)
}
