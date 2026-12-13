// SPDX-License-Identifier: Apache-2.0
// exponent and significand of 1.50 and 1.5 (U6).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_representation_one_point_five(_ r: Recorder) {
    r.record("trailing_zero", rep(dec("1.50")))
    r.record("short", rep(dec("1.5")))
    r.record("negative", rep(dec("-1.500")))
}
