// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_dividing_exponent_minus_100_rescaled(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 1, exponent: -100, isNegative: false)
    let rhs = NSDecimalNumber(mantissa: 1, exponent: -10, isNegative: false)
    let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
    let result = lhs.dividing(by: rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operandsBefore", before)
    r.record("operandsAfter", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
