// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_left_then_convert(_ r: Recorder) {
    let product = (2 * Measurement(value: 1.5, unit: UnitLength.kilometers)).converted(to: .meters)
    r.record("value", product.value)
    r.record("symbol", product.unit.symbol)
}
