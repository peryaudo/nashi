// SPDX-License-Identifier: Apache-2.0
// Sorting an array that holds NaN (U9).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_less_sorted_with_nan(_ r: Recorder) {
    let xs = [dec("2"), Decimal.nan, dec("-1")]
    r.record("sorted", xs.sorted().map { $0.description })
    r.record("max", xs.max()?.description)
}
