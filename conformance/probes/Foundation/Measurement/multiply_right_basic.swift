// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_right_basic(_ r: Recorder) {
    let product = Measurement(value: 2.5, unit: UnitLength.kilometers) * 3
    r.record("value", product.value)
    r.record("symbol", product.unit.symbol)
}
