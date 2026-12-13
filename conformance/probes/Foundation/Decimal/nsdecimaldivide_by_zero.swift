// SPDX-License-Identifier: Apache-2.0
// NSDecimalDivide by zero: the error and what the result holds (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimaldivide_by_zero(_ r: Recorder) {
    var a = Decimal(1)
    var b = Decimal(0)
    var result = Decimal(42)
    let e = NSDecimalDivide(&result, &a, &b, .plain)
    r.record("error", Int(e.rawValue))
    r.record("is_divide_by_zero", e == .divideByZero)
    r.record("result", result.description)
    r.record("isNaN", result.isNaN)
}
