// SPDX-License-Identifier: Apache-2.0
// exponent and significand of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_h_representation_values(_ r: Recorder) {
    r.record("thousands", rep(Decimal(45000)))
    r.record("parsed", rep(dec("0.2500")))
    r.record("negative", rep(dec("-7e4")))
    r.record("difference", rep(dec("10.5") - dec("0.5")))
}
