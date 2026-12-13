// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of 123.456 and of -2.5 (U3).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_double_123_456(_ r: Recorder) {
    let a: Double = 123.456
    r.record("a", rep(Decimal(a)))
    let b: Double = -2.5
    r.record("b", rep(Decimal(b)))
}
