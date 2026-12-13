// SPDX-License-Identifier: Apache-2.0
// A NaN significand.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_sign_nan(_ r: Recorder) {
    let x = Decimal(sign: .minus, exponent: 1, significand: Decimal.nan)
    r.record("value", rep(x))
    r.record("sign", String(describing: x.sign))
}
