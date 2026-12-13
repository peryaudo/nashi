// SPDX-License-Identifier: Apache-2.0
// exponent and significand of zero and NaN.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_representation_zero_and_nan(_ r: Recorder) {
    r.record("zero", rep(Decimal(0)))
    r.record("parsed_zero", rep(dec("0.000")))
    r.record("nan", rep(Decimal.nan))
}
