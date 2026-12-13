// SPDX-License-Identifier: Apache-2.0
// isTotallyOrdered across signs, zero and far exponents.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_istotallyordered_signs(_ r: Recorder) {
    let pairs: [(String, Decimal, Decimal)] = [
        ("negative", -1, 1),
        ("zeros", 0, dec("0.0")),
        ("far", dec("1e-100"), dec("1e100")),
        ("near", dec("1.0000000000000000000000000000000000001"), 1),
    ]
    for (key, a, b) in pairs {
        r.record(key, a.isTotallyOrdered(belowOrEqualTo: b))
    }
}
