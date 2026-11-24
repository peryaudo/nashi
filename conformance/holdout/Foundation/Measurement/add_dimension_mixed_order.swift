// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_dimension_mixed_order(_ r: Recorder) {
    let sum = Measurement(value: 250, unit: UnitMass.grams) + Measurement(value: 2, unit: UnitMass.kilograms)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
