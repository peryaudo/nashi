// SPDX-License-Identifier: Apache-2.0
// description of negative integers and fractions.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_description_negative_values(_ r: Recorder) {
    let a: Int = -4096
    r.record("integer", Decimal(a).description)
    r.record("fraction", dec("-0.00042").description)
    r.record("scaled", Decimal(sign: .minus, exponent: 5, significand: 8).description)
}
