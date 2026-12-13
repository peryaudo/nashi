// SPDX-License-Identifier: Apache-2.0
// An exponent below the type's range (U7).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_sign_small_exponent(_ r: Recorder) {
    let x = Decimal(sign: .plus, exponent: -200, significand: Decimal(1))
    r.record("value", rep(x))
    r.record("sign", String(describing: x.sign))
}
