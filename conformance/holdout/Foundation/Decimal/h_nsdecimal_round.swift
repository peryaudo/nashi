// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound of other values and scales.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_h_nsdecimal_round(_ r: Recorder) {
    for (i, (s, scale)) in [("2.345", 2), ("-2.355", 2), ("9.995", 2), ("1550", -2), ("-0.05", 1)].enumerated() {
        for (label, mode) in modes {
            var number = dec(s)
            var result = Decimal(9)
            NSDecimalRound(&result, &number, scale, mode)
            r.record("case\(i)_" + label, result.description)
        }
    }
}
