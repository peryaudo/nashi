// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_unit_basic(_ r: Recorder) {
    let unit = Unit(symbol: "widget")
    let difference = Measurement(value: 5, unit: unit) - Measurement(value: 1.5, unit: unit)
    r.record("value", difference.value)
    r.record("symbol", difference.unit.symbol)
}
