// SPDX-License-Identifier: Apache-2.0
// NSDecimalSubtract past the least finite magnitude (U5).
import Foundation
import ProbeKit

private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalsubtract_overflow(_ r: Recorder) {
    for (label, mode) in modes {
        var a = Decimal.leastFiniteMagnitude
        var b = Decimal.greatestFiniteMagnitude
        var result = Decimal()
        let e = NSDecimalSubtract(&result, &a, &b, mode)
        r.record(label + "_error", Int(e.rawValue))
        r.record(label + "_result", result.description)
    }
}
