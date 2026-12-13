// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound at other scales beyond the exponent range.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_h_nsdecimal_round_coarse(_ r: Recorder) {
    for scale in [-140, -172, -1000] {
        for text in ["7", "-3.5", "-2e127"] {
            for (label, mode) in modes {
                var number = dec(text)
                var result = Decimal(-9)
                NSDecimalRound(&result, &number, scale, mode)
                r.record("\(scale)_" + text + "_" + label, result.description)
            }
        }
    }
}
