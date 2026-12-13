// SPDX-License-Identifier: Apache-2.0
// init() gives zero.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_empty_is_zero(_ r: Recorder) {
    let x = Decimal()
    r.record("value", rep(x))
    r.record("equals_zero", x == 0)
}
