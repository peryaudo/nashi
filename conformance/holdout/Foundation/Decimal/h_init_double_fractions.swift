// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of other fractions.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_init_double_fractions(_ r: Recorder) {
    let a: Double = 0.7
    let b: Double = 2.0 / 3.0
    let c: Double = -9876.54321
    r.record("a", rep(Decimal(a)))
    r.record("b", rep(Decimal(b)))
    r.record("c", rep(Decimal(c)))
}
