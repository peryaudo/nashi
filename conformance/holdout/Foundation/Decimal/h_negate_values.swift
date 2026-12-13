// SPDX-License-Identifier: Apache-2.0
// negate() of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_negate_values(_ r: Recorder) {
    var a = dec("-0.0045")
    a.negate()
    r.record("a", rep(a))
    var b = Decimal.leastNonzeroMagnitude
    b.negate()
    r.record("b", b.description)
    var c = Decimal()
    c.negate()
    r.record("c_sign", String(describing: c.sign))
}
