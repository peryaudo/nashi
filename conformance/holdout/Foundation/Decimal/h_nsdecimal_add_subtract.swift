// SPDX-License-Identifier: Apache-2.0
// NSDecimalAdd and NSDecimalSubtract of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_h_nsdecimal_add_subtract(_ r: Recorder) {
    for (label, mode) in modes {
        var a = dec("-1e39")
        var b = dec("-6")
        var sum = Decimal()
        let e = NSDecimalAdd(&sum, &a, &b, mode)
        var difference = Decimal()
        let f = NSDecimalSubtract(&difference, &b, &a, mode)
        r.record(label + "_add", [Int(e.rawValue)])
        r.record(label + "_sum", sum.description)
        r.record(label + "_subtract", [Int(f.rawValue)])
        r.record(label + "_difference", difference.description)
    }
}
