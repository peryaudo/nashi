// SPDX-License-Identifier: Apache-2.0
// NSDecimalDivide with an exact quotient (U5).
import Foundation
import ProbeKit

private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimaldivide_exact(_ r: Recorder) {
    for (label, mode) in modes {
        var a = Decimal(10)
        var b = Decimal(4)
        var result = Decimal()
        let e = NSDecimalDivide(&result, &a, &b, mode)
        r.record(label + "_error", Int(e.rawValue))
        r.record(label + "_result", result.description)
    }
}
