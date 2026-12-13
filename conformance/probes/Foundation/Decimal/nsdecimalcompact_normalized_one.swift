// SPDX-License-Identifier: Apache-2.0
// NSDecimalCompact of 1 after normalizing gave it a negative exponent (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalcompact_normalized_one(_ r: Recorder) {
    var a = Decimal(1)
    var b = dec("0.00001")
    _ = NSDecimalNormalize(&a, &b, .plain)
    r.record("exponent_before", a.exponent)
    NSDecimalCompact(&a)
    r.record("after", rep(a))
}
