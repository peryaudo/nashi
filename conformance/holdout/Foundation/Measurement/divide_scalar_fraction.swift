// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_scalar_fraction(_ r: Recorder) {
    let unit = Unit(symbol: "token")
    let quotient = 1 / Measurement(value: 8, unit: unit)
    r.record("value", quotient.value)
    r.record("unitIdentical", quotient.unit === unit)
}
