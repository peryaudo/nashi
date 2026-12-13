// SPDX-License-Identifier: Apache-2.0
// exponent and significand of 100 from an integer and from text (U6).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_representation_hundred(_ r: Recorder) {
    r.record("integer", rep(Decimal(100)))
    r.record("string", rep(dec("100")))
    r.record("scientific", rep(dec("1e2")))
}
