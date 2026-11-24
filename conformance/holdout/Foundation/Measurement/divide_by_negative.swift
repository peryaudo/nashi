// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_by_negative(_ r: Recorder) {
    let unit = Unit(symbol: "token")
    let quotient = Measurement(value: 9, unit: unit) / -4
    r.record("value", quotient.value)
    r.record("unitIdentical", quotient.unit === unit)
}
