// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_dividing_exponent_minus_100_prepared(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 1, exponent: -100, isNegative: false)
    let rhs = NSDecimalNumber(mantissa: 1, exponent: 0, isNegative: false)
    r.record("operands", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
