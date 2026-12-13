// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of 0.1 and of 1/3 (U3).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_double_tenth_and_third(_ r: Recorder) {
    let tenth: Double = 0.1
    r.record("tenth", rep(Decimal(tenth)))
    let third: Double = 1.0 / 3.0
    r.record("third", rep(Decimal(third)))
}
