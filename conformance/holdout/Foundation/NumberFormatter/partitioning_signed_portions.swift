// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_partitioning_signed_portions(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 3825, exponent: -3, isNegative: true)
    let rhs = NSDecimalNumber(mantissa: 25, exponent: -1, isNegative: false)
    let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
    let result: NSDecimalNumber = lhs.dividing(by: rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operandsBefore", before)
    r.record("operandsAfter", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
