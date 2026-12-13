// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound of the documented table's values at scale 1 (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalround_positive(_ r: Recorder) {
    let inputs = ["1.24", "1.26", "1.25", "1.35"]
    for (i, s) in inputs.enumerated() {
        for (label, mode) in modes {
            var number = dec(s)
            var result = Decimal(42)
            NSDecimalRound(&result, &number, 1, mode)
            r.record("case\(i)_" + label, result.description)
        }
    }
}
