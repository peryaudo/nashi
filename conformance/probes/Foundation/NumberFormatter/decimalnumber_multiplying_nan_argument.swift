// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_multiplying_nan_argument(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 2, exponent: 0, isNegative: false)
    let rhs = NSDecimalNumber.notANumber
    let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
    let result: NSDecimalNumber = lhs.multiplying(by: rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operandsBefore", before)
    r.record("operandsAfter", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
