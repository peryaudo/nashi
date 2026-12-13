// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiply of two ordinary values (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalmultiply_basic(_ r: Recorder) {
    for (label, mode) in modes {
        var a = dec("12.5")
        var b = dec("-0.04")
        var result = Decimal()
        let e = NSDecimalMultiply(&result, &a, &b, mode)
        r.record(label + "_error", Int(e.rawValue))
        r.record(label + "_result", result.description)
    }
}
