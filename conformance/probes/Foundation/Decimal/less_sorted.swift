// SPDX-License-Identifier: Apache-2.0
// Sorting, min, max and ranges by Comparable.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_less_sorted(_ r: Recorder) {
    let xs = [dec("3"), dec("-1.5"), dec("2.999"), dec("0"), dec("10")]
    r.record("sorted", xs.sorted().map { $0.description })
    r.record("min", xs.min()?.description)
    r.record("max", xs.max()?.description)
    r.record("in_range", (dec("1") ... dec("3")).contains(dec("2.5")))
    r.record("greater_or_equal", dec("2") >= dec("2.00"))
}
