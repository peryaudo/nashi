// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiply with unnamed modes where the result needs rounding (U5, U12).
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

func probe_Foundation_Decimal_nsdecimalmultiply_unnamed_mode(_ r: Recorder) {
    let inputs: [(String, String)] = [("99999999999999999999", "99999999999999999999"), ("340282366920938463463374607431768211", "1005"), ("-340282366920938463463374607431768211", "1015")]
    for (i, pair) in inputs.enumerated() {
        for (label, mode) in modes {
            var a = dec(pair.0)
            var b = dec(pair.1)
            var result = Decimal(42)
            let e = NSDecimalMultiply(&result, &a, &b, mode)
            r.record("case\(i)_" + label + "_error", Int(e.rawValue))
            r.record("case\(i)_" + label + "_result", result.description)
        }
    }
}
