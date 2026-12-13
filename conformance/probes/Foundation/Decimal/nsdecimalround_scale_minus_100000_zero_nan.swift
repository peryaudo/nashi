// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound of zero and NaN at scale -100000 into a nonzero destination (U5).
import Foundation
import ProbeKit

private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalround_scale_minus_100000_zero_nan(_ r: Recorder) {
    let inputs: [(String, Decimal)] = [
        ("zero", Decimal(0)), ("nan", Decimal.nan),
    ]
    for (input, value) in inputs {
        for (label, mode) in modes {
            var number = value
            var result = Decimal(42)
            NSDecimalRound(&result, &number, -100_000, mode)
            r.record(input + "_" + label, result.description)
            r.record(input + "_" + label + "_exponent", result.exponent)
        }
    }
}
