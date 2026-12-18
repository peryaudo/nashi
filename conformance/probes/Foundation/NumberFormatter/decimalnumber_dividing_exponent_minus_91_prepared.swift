// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_dividing_exponent_minus_91_prepared(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 1, exponent: -91, isNegative: false)
    let rhs = NSDecimalNumber(mantissa: 1, exponent: 0, isNegative: false)
    r.record("operands", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
