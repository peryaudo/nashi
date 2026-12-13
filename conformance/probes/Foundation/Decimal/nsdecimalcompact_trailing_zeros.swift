// SPDX-License-Identifier: Apache-2.0
// NSDecimalCompact of parsed values with trailing zeros (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalcompact_trailing_zeros(_ r: Recorder) {
    var a = dec("1.5000")
    r.record("before", rep(a))
    NSDecimalCompact(&a)
    r.record("after", rep(a))
    var b = dec("12000")
    NSDecimalCompact(&b)
    r.record("integer_after", rep(b))
}
