// SPDX-License-Identifier: Apache-2.0
// NSDecimalCopy and NSDecimalCompare of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_nsdecimal_copy_compare(_ r: Recorder) {
    var a = dec("0.0007")
    var b = Decimal()
    NSDecimalCopy(&b, &a)
    r.record("copy", rep(b))
    r.record("same", NSDecimalCompare(&a, &b).rawValue)
    var c = dec("-0.0008")
    r.record("greater", NSDecimalCompare(&a, &c).rawValue)
    r.record("less", NSDecimalCompare(&c, &a).rawValue)
    var nan = Decimal.nan
    r.record("nan", NSDecimalCompare(&c, &nan).rawValue)
}
