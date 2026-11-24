// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_right_nan(_ r: Recorder) {
    let product = Measurement(value: 2, unit: UnitMass.kilograms) * Double.nan
    r.record("isNaN", product.value.isNaN)
    r.record("symbol", product.unit.symbol)
}
