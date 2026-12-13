// SPDX-License-Identifier: Apache-2.0
// += and -= keep a running total.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_compound_add_subtract(_ r: Recorder) {
    var total = dec("10")
    total += dec("0.5")
    r.record("after_add", total.description)
    total -= dec("20.25")
    r.record("after_subtract", total.description)
}
