// SPDX-License-Identifier: Apache-2.0
// NSDecimalPower with unnamed modes where the power needs rounding (U5, U12).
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

func probe_Foundation_Decimal_nsdecimalpower_unnamed_mode(_ r: Recorder) {
    let inputs: [(String, Int)] = [("99999999999999999999", 2), ("-12345678901234567895", 3), ("3", -1)]
    for (i, input) in inputs.enumerated() {
        for (label, mode) in modes {
            var number = dec(input.0)
            var result = Decimal(42)
            let e = NSDecimalPower(&result, &number, input.1, mode)
            r.record("case\(i)_" + label + "_error", Int(e.rawValue))
            r.record("case\(i)_" + label + "_result", result.description)
        }
    }
}
