// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_unit_negative(_ r: Recorder) {
    let unit = Unit(symbol: "token")
    let sum = Measurement(value: -7.5, unit: unit) + Measurement(value: 2.25, unit: unit)
    r.record("value", sum.value)
    r.record("unitIdentical", sum.unit === unit)
}
