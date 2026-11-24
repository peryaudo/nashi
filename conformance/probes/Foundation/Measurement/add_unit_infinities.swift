// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_unit_infinities(_ r: Recorder) {
    let unit = Unit(symbol: "widget")
    let sum = Measurement(value: Double.infinity, unit: unit) + Measurement(value: -Double.infinity, unit: unit)
    let large = Measurement(value: Double.greatestFiniteMagnitude, unit: unit) + Measurement(value: Double.greatestFiniteMagnitude, unit: unit)
    r.record("isNaN", sum.value.isNaN)
    r.record("overflow", large.value)
}
