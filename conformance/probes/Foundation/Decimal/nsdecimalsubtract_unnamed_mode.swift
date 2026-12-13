// SPDX-License-Identifier: Apache-2.0
// NSDecimalSubtract with unnamed modes where the difference exceeds the mantissa (U5, U12).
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
private func largestMantissa() -> Decimal {
    var greatest = Decimal.greatestFiniteMagnitude
    var result = Decimal()
    _ = NSDecimalMultiplyByPowerOf10(&result, &greatest, -127, .plain)
    return result
}

func probe_Foundation_Decimal_nsdecimalsubtract_unnamed_mode(_ r: Recorder) {
    r.record("largest", largestMantissa().description)
    for text in ["-10", "-12", "-20"] {
        for (label, mode) in modes {
            var a = largestMantissa()
            var b = dec(text)
            var result = Decimal(42)
            let e = NSDecimalSubtract(&result, &a, &b, mode)
            r.record(text + "_" + label + "_error", Int(e.rawValue))
            r.record(text + "_" + label + "_result", result.description)
        }
    }
}
