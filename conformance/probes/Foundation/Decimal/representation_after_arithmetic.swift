// SPDX-License-Identifier: Apache-2.0
// exponent of results of arithmetic (U6).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_representation_after_arithmetic(_ r: Recorder) {
    r.record("product", rep(dec("2.5") * 4))
    r.record("sum", rep(dec("0.25") + dec("0.75")))
    r.record("quotient", rep(Decimal(100) / 1))
}
