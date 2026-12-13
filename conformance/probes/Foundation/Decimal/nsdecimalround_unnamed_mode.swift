// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound with rounding modes outside the four named ones (U5, U12).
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

func probe_Foundation_Decimal_nsdecimalround_unnamed_mode(_ r: Recorder) {
    let inputs: [(String, Int)] = [("1.25", 1), ("-1.25", 1), ("1.35", 1), ("1.26", 1), ("-1.24", 1), ("125", -1)]
    for (text, scale) in inputs {
        for (label, mode) in modes {
            var number = dec(text)
            var result = Decimal(42)
            NSDecimalRound(&result, &number, scale, mode)
            r.record(text + "_" + label, result.description)
        }
    }
}
