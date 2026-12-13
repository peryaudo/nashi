// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiplyByPowerOf10 with unnamed modes inside and outside the range (U5, U12).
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

func probe_Foundation_Decimal_nsdecimalmultiplybypowerof10_unnamed_mode(_ r: Recorder) {
    let powers: [Int16] = [3, 200, -200]
    for power in powers {
        for (label, mode) in modes {
            var number = dec("-1.25")
            var result = Decimal(42)
            let e = NSDecimalMultiplyByPowerOf10(&result, &number, power, mode)
            r.record("by\(power)_" + label + "_error", Int(e.rawValue))
            r.record("by\(power)_" + label + "_result", result.description)
        }
    }
}
