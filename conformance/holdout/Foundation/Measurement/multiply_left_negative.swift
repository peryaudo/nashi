// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_left_negative(_ r: Recorder) {
    let unit = Unit(symbol: "token")
    let product = -2.5 * Measurement(value: 4, unit: unit)
    r.record("value", product.value)
    r.record("unitIdentical", product.unit === unit)
}
