// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiply of the least nonzero magnitude by itself (U5).
import Foundation
import ProbeKit

private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_nsdecimalmultiply_underflow(_ r: Recorder) {
    for (label, mode) in modes {
        var a = Decimal.leastNonzeroMagnitude
        var b = Decimal.leastNonzeroMagnitude
        var result = Decimal()
        let e = NSDecimalMultiply(&result, &a, &b, mode)
        r.record(label + "_error", Int(e.rawValue))
        r.record(label + "_result", result.description)
    }
}
