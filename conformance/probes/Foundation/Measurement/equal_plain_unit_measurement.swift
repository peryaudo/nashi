// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_plain_unit_measurement(_ r: Recorder) {
    let a = Measurement(value: 2, unit: Unit(symbol: "k"))
    let b = Measurement(value: 2, unit: Unit(symbol: "k"))
    r.record("equalSymbols", a == b)
    r.record("sum", (a + b).value)
    r.record("difference", (a - b).value)
    let c = Measurement(value: 2, unit: Unit(symbol: "j"))
    r.record("otherSymbol", a == c)
}
