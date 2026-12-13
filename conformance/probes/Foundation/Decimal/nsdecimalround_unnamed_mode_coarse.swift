// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound with an unnamed mode at a scale no Decimal's unit reaches (U5, U12).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [
    ("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers),
    ("raw4", NSDecimalNumber.RoundingMode(rawValue: 4)!),
    ("raw5", NSDecimalNumber.RoundingMode(rawValue: 5)!),
    ("max", NSDecimalNumber.RoundingMode(rawValue: UInt.max)!),
]

func probe_Foundation_Decimal_nsdecimalround_unnamed_mode_coarse(_ r: Recorder) {
    for text in ["1", "-1", "6e127"] {
        for (label, mode) in modes {
            var number = dec(text)
            var result = Decimal(42)
            NSDecimalRound(&result, &number, -200, mode)
            r.record(text + "_" + label, result.description)
            r.record(text + "_" + label + "_exponent", result.exponent)
        }
    }
}
