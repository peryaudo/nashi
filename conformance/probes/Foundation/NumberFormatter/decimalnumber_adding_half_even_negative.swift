// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_adding_half_even_negative(_ r: Recorder) {
    let lhs = Decimal(string: "-99999999999999999999999999999999999998", locale: Locale(identifier: "en_US_POSIX"))! as NSDecimalNumber
    let rhs = NSDecimalNumber(mantissa: 5, exponent: -1, isNegative: true)
    let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
    let result = lhs.adding(rhs)
    r.record("resultString", result.stringValue)
    r.record("resultDecimal", result.decimalValue.description)
    r.record("operandsBefore", before)
    r.record("operandsAfter", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
