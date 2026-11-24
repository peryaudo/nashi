// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_unit_equal_symbols(_ r: Recorder) {
    let first = Unit(symbol: "widget")
    let second = Unit(symbol: "widget")
    let difference = Measurement(value: 2, unit: first) - Measurement(value: 6, unit: second)
    r.record("value", difference.value)
    r.record("unitIsLeft", difference.unit === first)
}
