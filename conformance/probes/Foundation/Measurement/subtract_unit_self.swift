// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_unit_self(_ r: Recorder) {
    let unit = Unit(symbol: "widget")
    let amount = Measurement(value: 0.1, unit: unit)
    let difference = amount - amount
    r.record("value", difference.value)
    r.record("signIsMinus", difference.value.sign == .minus)
}
