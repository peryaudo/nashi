// SPDX-License-Identifier: Apache-2.0
// isTotallyOrdered with NaN on either side (U19).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_istotallyordered_nan(_ r: Recorder) {
    let pairs: [(String, Decimal, Decimal)] = [
        ("nan_one", Decimal.nan, 1),
        ("one_nan", 1, Decimal.nan),
        ("nan_nan", Decimal.nan, Decimal.nan),
    ]
    for (key, a, b) in pairs {
        r.record(key, a.isTotallyOrdered(belowOrEqualTo: b))
    }
}
