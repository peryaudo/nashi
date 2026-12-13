// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound at scale -165, whose unit 10^165 still fits the mantissa at exponent 127 into a nonzero destination (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalround_scale_minus_165(_ r: Recorder) {
    let inputs: [(String, Decimal)] = [
        ("one", Decimal(1)), ("minus_one", Decimal(-1)), ("large", dec("6e127")),
        ("greatest", Decimal.greatestFiniteMagnitude), ("least", -Decimal.greatestFiniteMagnitude),
    ]
    for (input, value) in inputs {
        for (label, mode) in modes {
            var number = value
            var result = Decimal(42)
            NSDecimalRound(&result, &number, -165, mode)
            r.record(input + "_" + label, result.description)
            r.record(input + "_" + label + "_exponent", result.exponent)
        }
    }
}
