// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_unit_reduce(_ r: Recorder) {
    let unit = Unit(symbol: "widget")
    let parts = [1.0, 2.0, 3.5].map { Measurement(value: $0, unit: unit) }
    let total = parts.reduce(Measurement(value: 0, unit: unit), +)
    r.record("value", total.value)
    r.record("symbol", total.unit.symbol)
}
