// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_left_zero(_ r: Recorder) {
    let product = 0 * Measurement(value: -4, unit: UnitMass.grams)
    r.record("isZero", product.value == 0)
    r.record("signIsMinus", product.value.sign == .minus)
    r.record("symbol", product.unit.symbol)
}
