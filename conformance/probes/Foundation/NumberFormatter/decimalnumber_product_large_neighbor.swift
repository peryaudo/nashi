// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_product_large_neighbor(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 1, exponent: 127, isNegative: false)
    let rhs = NSDecimalNumber(mantissa: 1, exponent: 0, isNegative: false)
    let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
    let result: NSDecimalNumber = lhs.multiplying(by: rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operandsBefore", before)
    r.record("operandsAfter", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
