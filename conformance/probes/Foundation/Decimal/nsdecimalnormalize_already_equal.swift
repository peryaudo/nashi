// SPDX-License-Identifier: Apache-2.0
// NSDecimalNormalize of operands with equal exponents (U5).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalnormalize_already_equal(_ r: Recorder) {
    var a = Decimal(3)
    var b = Decimal(4)
    r.record("before_a_exponent", a.exponent)
    r.record("before_b_exponent", b.exponent)
    let e = NSDecimalNormalize(&a, &b, .plain)
    r.record("error", Int(e.rawValue))
    r.record("a", rep(a))
    r.record("b", rep(b))
}
