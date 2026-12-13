// SPDX-License-Identifier: Apache-2.0
// A fraction significand scaled by 10 to the 2nd (U7).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_sign_fraction_significand(_ r: Recorder) {
    let x = Decimal(sign: .plus, exponent: 2, significand: dec("1.5"))
    r.record("value", rep(x))
    r.record("sign", String(describing: x.sign))
}
