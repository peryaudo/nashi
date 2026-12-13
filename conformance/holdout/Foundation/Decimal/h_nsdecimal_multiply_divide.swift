// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiply and NSDecimalDivide of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_h_nsdecimal_multiply_divide(_ r: Recorder) {
    for (label, mode) in modes {
        var a = dec("98765432109876543215")
        var b = dec("-22222222222222222225")
        var product = Decimal()
        let e = NSDecimalMultiply(&product, &a, &b, mode)
        var c = Decimal(5)
        var d = Decimal(7)
        var quotient = Decimal()
        let f = NSDecimalDivide(&quotient, &c, &d, mode)
        r.record(label + "_multiply", Int(e.rawValue))
        r.record(label + "_product", product.description)
        r.record(label + "_divide", Int(f.rawValue))
        r.record(label + "_quotient", quotient.description)
    }
}
