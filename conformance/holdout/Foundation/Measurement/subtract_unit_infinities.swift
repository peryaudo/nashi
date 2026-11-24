// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_unit_infinities(_ r: Recorder) {
    let unit = Unit(symbol: "token")
    let same = Measurement(value: Double.infinity, unit: unit) - Measurement(value: Double.infinity, unit: unit)
    let opposite = Measurement(value: -Double.infinity, unit: unit) - Measurement(value: Double.infinity, unit: unit)
    r.record("isNaN", same.value.isNaN)
    r.record("opposite", opposite.value)
}
