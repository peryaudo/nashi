// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_dimension_equal_custom_units(_ r: Recorder) {
    let first = UnitLength(symbol: "smoot", converter: UnitConverterLinear(coefficient: 1.7018))
    let second = UnitLength(symbol: "smoot", converter: UnitConverterLinear(coefficient: 1.7018))
    let sum = Measurement(value: 1, unit: first) + Measurement(value: 2, unit: second)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
