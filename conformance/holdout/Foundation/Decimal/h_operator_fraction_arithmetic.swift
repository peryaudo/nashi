// SPDX-License-Identifier: Apache-2.0
// Sums, differences and products of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_operator_fraction_arithmetic(_ r: Recorder) {
    r.record("sum", (dec("19.99") + dec("0.02")).description)
    r.record("difference", (dec("100") - dec("0.001")).description)
    r.record("product", (dec("-0.125") * dec("-64")).description)
    r.record("nan", (Decimal(9) * Decimal.nan).isNaN)
}
