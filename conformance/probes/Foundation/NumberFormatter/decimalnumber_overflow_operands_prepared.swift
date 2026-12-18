// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_overflow_operands_prepared(_ r: Recorder) {
    let lhs = NSDecimalNumber(mantissa: 1, exponent: 127, isNegative: false)
    let rhs = NSDecimalNumber(mantissa: 1, exponent: 127, isNegative: false)
    r.record("operands", [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
}
