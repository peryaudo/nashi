// SPDX-License-Identifier: Apache-2.0
// sign plus with a negative significand (U7).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_sign_plus_negative_significand(_ r: Recorder) {
    let x = Decimal(sign: .plus, exponent: 0, significand: Decimal(-5))
    r.record("value", rep(x))
    r.record("sign", String(describing: x.sign))
}
