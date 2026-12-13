// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound at scale -1 (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalround_negative_scale(_ r: Recorder) {
    let inputs = ["125", "-125", "135", "4"]
    for (i, s) in inputs.enumerated() {
        for (label, mode) in modes {
            var number = dec(s)
            var result = Decimal(42)
            NSDecimalRound(&result, &number, -1, mode)
            r.record("case\(i)_" + label, result.description)
        }
    }
}
