// SPDX-License-Identifier: Apache-2.0
// Products of fractions and negative numbers.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_operator_multiply_basic(_ r: Recorder) {
    r.record("product", (dec("1.5") * dec("-2.25")).description)
    r.record("zero", (dec("-7") * 0).description)
}
