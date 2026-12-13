// SPDX-License-Identifier: Apache-2.0
// Errors of the functions with other operands.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_errors(_ r: Recorder) {
    var a = dec("1e100")
    var b = dec("1e100")
    var tiny = dec("1e-100")
    var zero = Decimal(0)
    var result = Decimal(9)
    r.record("overflow", Int(NSDecimalMultiply(&result, &a, &b, .down).rawValue))
    r.record("overflow_result", result.description)
    var other = Decimal(9)
    r.record("underflow", Int(NSDecimalMultiply(&other, &tiny, &tiny, .up).rawValue))
    r.record("underflow_result", other.description)
    var third = Decimal(9)
    var seven = Decimal(-7)
    r.record("by_zero", Int(NSDecimalDivide(&third, &seven, &zero, .bankers).rawValue))
    r.record("by_zero_result", third.description)
}
