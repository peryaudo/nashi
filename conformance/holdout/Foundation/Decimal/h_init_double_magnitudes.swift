// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of other magnitudes.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_init_double_magnitudes(_ r: Recorder) {
    let a: Double = 3.5e-20
    let b: Double = 6.02e23
    let c: Double = 1e140
    r.record("a", rep(Decimal(a)))
    r.record("b", rep(Decimal(b)))
    r.record("c", rep(Decimal(c)))
}
