// SPDX-License-Identifier: Apache-2.0
// NSDecimalCompact of zero and NaN.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalcompact_zero_and_nan(_ r: Recorder) {
    var zero = Decimal(0)
    NSDecimalCompact(&zero)
    r.record("zero", rep(zero))
    var nan = Decimal.nan
    NSDecimalCompact(&nan)
    r.record("nan", rep(nan))
}
