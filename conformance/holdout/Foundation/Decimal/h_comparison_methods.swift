// SPDX-License-Identifier: Apache-2.0
// The comparison methods with other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_comparison_methods(_ r: Recorder) {
    let pairs: [(String, Decimal, Decimal)] = [
        ("a", dec("-7.5"), dec("-7.50")),
        ("b", dec("-8"), dec("-9")),
        ("c", dec("0.1"), dec("0.11")),
        ("d", Decimal.nan, dec("-100")),
        ("e", Decimal.leastFiniteMagnitude, Decimal.nan),
    ]
    for (key, a, b) in pairs {
        r.record(key, [a.isEqual(to: b), a.isLess(than: b), a.isLessThanOrEqualTo(b), a.isTotallyOrdered(belowOrEqualTo: b)])
    }
}
