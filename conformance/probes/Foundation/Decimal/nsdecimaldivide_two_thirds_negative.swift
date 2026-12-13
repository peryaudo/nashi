// SPDX-License-Identifier: Apache-2.0
// NSDecimalDivide of -2 by 3 under each mode (U5).
import Foundation
import ProbeKit

private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimaldivide_two_thirds_negative(_ r: Recorder) {
    for (label, mode) in modes {
        var a = Decimal(-2)
        var b = Decimal(3)
        var result = Decimal()
        let e = NSDecimalDivide(&result, &a, &b, mode)
        r.record(label + "_error", Int(e.rawValue))
        r.record(label + "_result", result.description)
    }
}
