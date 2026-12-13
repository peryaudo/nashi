// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound with other unnamed modes.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [
    ("raw7", NSDecimalNumber.RoundingMode(rawValue: 7)!),
    ("raw100", NSDecimalNumber.RoundingMode(rawValue: 100)!),
]

func probe_Foundation_Decimal_h_nsdecimal_unnamed_round(_ r: Recorder) {
    let inputs: [(String, Int)] = [("2.5", 0), ("-7.35", 1), ("0.009", 2), ("-4", -1)]
    for (text, scale) in inputs {
        for (label, mode) in modes {
            var number = dec(text)
            var result = Decimal(-9)
            NSDecimalRound(&result, &number, scale, mode)
            r.record(text + "_" + label, result.description)
        }
    }
}
