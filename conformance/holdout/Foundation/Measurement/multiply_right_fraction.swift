// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_right_fraction(_ r: Recorder) {
    let product = Measurement(value: 9, unit: UnitDuration.hours) * 0.25
    r.record("value", product.value)
    r.record("symbol", product.unit.symbol)
}
