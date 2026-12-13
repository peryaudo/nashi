// SPDX-License-Identifier: Apache-2.0
// NSDecimalSubtract whose difference needs more than 38 digits (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalsubtract_loss(_ r: Recorder) {
    for (label, mode) in modes {
        var a = dec("1e38")
        var b = dec("4")
        var result = Decimal()
        let e = NSDecimalSubtract(&result, &a, &b, mode)
        r.record(label + "_error", Int(e.rawValue))
        r.record(label + "_result", result.description)
    }
}
