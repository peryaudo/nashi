// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_squaring_fractional_portions(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 375, exponent: -2, isNegative: false)
    let rhs = lhs
    let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
    let result: NSDecimalNumber = lhs.multiplying(by: rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operandsBefore", before)
    r.record("operandsAfter", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
