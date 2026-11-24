// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_unit_basic(_ r: Recorder) {
    let unit = Unit(symbol: "widget")
    let sum = Measurement(value: 1.5, unit: unit) + Measurement(value: 2, unit: unit)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
