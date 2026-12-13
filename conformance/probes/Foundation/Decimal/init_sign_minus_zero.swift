// SPDX-License-Identifier: Apache-2.0
// sign minus with a zero significand.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_sign_minus_zero(_ r: Recorder) {
    let x = Decimal(sign: .minus, exponent: 3, significand: Decimal(0))
    r.record("value", rep(x))
    r.record("sign", String(describing: x.sign))
}
