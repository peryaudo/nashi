// SPDX-License-Identifier: Apache-2.0
// NSDecimalNormalize and NSDecimalCompact of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_nsdecimal_normalize_compact(_ r: Recorder) {
    var a = dec("250")
    var b = dec("0.004")
    let e = NSDecimalNormalize(&a, &b, .down)
    r.record("error", Int(e.rawValue))
    r.record("a", rep(a))
    r.record("b", rep(b))
    NSDecimalCompact(&a)
    r.record("compacted", rep(a))
}
