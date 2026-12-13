// SPDX-License-Identifier: Apache-2.0
// NSDecimalNormalize with unnamed modes where one operand loses digits (U5, U12).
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

func probe_Foundation_Decimal_nsdecimalnormalize_unnamed_mode(_ r: Recorder) {
    for text in ["15", "-15", "25", "17"] {
        for (label, mode) in modes {
            var a = dec("1e39")
            var b = dec(text)
            let e = NSDecimalNormalize(&a, &b, mode)
            r.record(text + "_" + label + "_error", Int(e.rawValue))
            r.record(text + "_" + label + "_a", a.description)
            r.record(text + "_" + label + "_b", b.description)
            r.record(text + "_" + label + "_b_exponent", b.exponent)
        }
    }
}
