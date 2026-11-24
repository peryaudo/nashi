// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_non_dimension_symbols(_ r: Recorder) {
    let first = Unit(symbol: "token")
    let second = Unit(symbol: "token")
    let third = Unit(symbol: "Token")
    r.record("sameSymbol", Measurement(value: 1, unit: first) == Measurement(value: 1, unit: second))
    r.record("otherCase", Measurement(value: 1, unit: first) == Measurement(value: 1, unit: third))
}
