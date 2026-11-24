// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_value_set_keeps_unit(_ r: Recorder) {
    let unit = Unit(symbol: "crate")
    var crates = Measurement(value: 2, unit: unit)
    crates.value -= 5
    r.record("value", crates.value)
    r.record("sameUnit", crates.unit === unit)
}
