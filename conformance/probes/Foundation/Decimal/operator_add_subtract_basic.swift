// SPDX-License-Identifier: Apache-2.0
// Sums and differences of fractions.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_operator_add_subtract_basic(_ r: Recorder) {
    r.record("sum", (dec("0.1") + dec("0.2")).description)
    r.record("difference", (dec("1") - dec("0.9")).description)
    r.record("cancel", (dec("2.50") - dec("2.5")).description)
}
