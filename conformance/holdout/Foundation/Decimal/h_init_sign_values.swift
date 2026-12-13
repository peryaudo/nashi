// SPDX-License-Identifier: Apache-2.0
// init(sign:exponent:significand:) with other inputs.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_init_sign_values(_ r: Recorder) {
    r.record("a", rep(Decimal(sign: .plus, exponent: -3, significand: -25)))
    r.record("b", rep(Decimal(sign: .minus, exponent: 4, significand: dec("0.5"))))
    r.record("c", rep(Decimal(sign: .minus, exponent: 130, significand: 2)))
    r.record("d", rep(Decimal(sign: .plus, exponent: -130, significand: 2)))
}
