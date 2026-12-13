// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of 1e-10 and 1e20 (U3).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_double_tiny_and_large(_ r: Recorder) {
    let tiny: Double = 1e-10
    r.record("tiny", rep(Decimal(tiny)))
    let large: Double = 1e20
    r.record("large", rep(Decimal(large)))
}
