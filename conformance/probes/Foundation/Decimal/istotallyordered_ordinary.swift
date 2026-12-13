// SPDX-License-Identifier: Apache-2.0
// isTotallyOrdered of smaller, greater and equal values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_istotallyordered_ordinary(_ r: Recorder) {
    let pairs: [(String, Decimal, Decimal)] = [
        ("less", 1, 2),
        ("greater", 2, 1),
        ("equal", 1, dec("1.00")),
    ]
    for (key, a, b) in pairs {
        r.record(key, a.isTotallyOrdered(belowOrEqualTo: b))
    }
}
