// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_unit_equal_symbols(_ r: Recorder) {
    let first = Unit(symbol: "widget")
    let second = Unit(symbol: "widget")
    r.record("unitsEqual", first.isEqual(second))
    let sum = Measurement(value: 4, unit: first) + Measurement(value: 6, unit: second)
    r.record("value", sum.value)
    r.record("unitIsLeft", sum.unit === first)
}
