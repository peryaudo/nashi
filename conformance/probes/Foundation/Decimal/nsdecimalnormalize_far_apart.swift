// SPDX-License-Identifier: Apache-2.0
// NSDecimalNormalize of operands too far apart to keep all digits (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalnormalize_far_apart(_ r: Recorder) {
    var a = dec("1e30")
    var b = dec("1e-30")
    r.record("before_a_exponent", a.exponent)
    r.record("before_b_exponent", b.exponent)
    let e = NSDecimalNormalize(&a, &b, .plain)
    r.record("error", Int(e.rawValue))
    r.record("a", rep(a))
    r.record("b", rep(b))
}
