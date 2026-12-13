// SPDX-License-Identifier: Apache-2.0
// The exponent NSDecimalRound of zero and NaN leaves at other negative scales.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_h_nsdecimal_round_zero_nan_exponents(_ r: Recorder) {
    let inputs: [(String, Decimal)] = [
        ("zero", Decimal(0)), ("zero_small", Decimal(string: "0.00000", locale: posix)!), ("nan", Decimal.nan),
    ]
    for (input, value) in inputs {
        for scale in [-3, -126, -129, -1000] {
            for (label, mode) in modes {
                var number = value
                var result = Decimal(-9)
                NSDecimalRound(&result, &number, scale, mode)
                r.record("\(scale)_" + input + "_" + label, result.description)
                r.record("\(scale)_" + input + "_" + label + "_exponent", result.exponent)
            }
        }
    }
}
