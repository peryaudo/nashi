// SPDX-License-Identifier: Apache-2.0
// Which exponent NSDecimalRound of zero and NaN leaves at scales -1, -127, -128, -166 and -200 (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]
private let scales: [(String, Int)] = [("m1", -1), ("m127", -127), ("m128", -128), ("m166", -166), ("m200", -200)]

func probe_Foundation_Decimal_nsdecimalround_scale_zero_nan_exponents(_ r: Recorder) {
    let inputs: [(String, Decimal)] = [
        ("zero", Decimal(0)), ("zero_thousandths", Decimal(string: "0.000", locale: posix)!), ("nan", Decimal.nan),
    ]
    for (input, value) in inputs {
        r.record(input + "_input_exponent", value.exponent)
        for (at, scale) in scales {
            for (label, mode) in modes {
                var number = value
                var result = Decimal(42)
                NSDecimalRound(&result, &number, scale, mode)
                let key = input + "_" + at + "_" + label
                r.record(key, result.description)
                r.record(key + "_exponent", result.exponent)
            }
        }
    }
}
