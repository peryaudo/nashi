// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_product_largest_power_neighbor(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 1, exponent: 127, isNegative: false)
    let rhs = NSDecimalNumber(mantissa: 1, exponent: 38, isNegative: false)
    let result = lhs.multiplying(by: rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operands", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
