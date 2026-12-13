// SPDX-License-Identifier: Apache-2.0
// Rounding arithmetic with other unnamed modes.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [
    ("raw7", NSDecimalNumber.RoundingMode(rawValue: 7)!),
    ("raw100", NSDecimalNumber.RoundingMode(rawValue: 100)!),
]

func probe_Foundation_Decimal_h_nsdecimal_unnamed_arithmetic(_ r: Recorder) {
    for (label, mode) in modes {
        var a = dec("77777777777777777777")
        var b = dec("66666666666666666666")
        var result = Decimal(-9)
        var e = NSDecimalMultiply(&result, &a, &b, mode)
        r.record("multiply_" + label + "_error", Int(e.rawValue))
        r.record("multiply_" + label, result.description)
        var seven = dec("5")
        var nine = dec("9")
        e = NSDecimalDivide(&result, &seven, &nine, mode)
        r.record("divide_" + label + "_error", Int(e.rawValue))
        r.record("divide_" + label, result.description)
        var big = dec("-4e40")
        var small = dec("-35")
        e = NSDecimalAdd(&result, &big, &small, mode)
        r.record("add_" + label + "_error", Int(e.rawValue))
        r.record("add_" + label, result.description)
        e = NSDecimalNormalize(&big, &small, mode)
        r.record("normalize_" + label + "_error", Int(e.rawValue))
        r.record("normalize_" + label, small.description)
    }
}
