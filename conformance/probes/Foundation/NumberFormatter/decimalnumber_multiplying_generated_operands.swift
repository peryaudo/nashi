// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_multiplying_generated_operands(_ r: Recorder) {
    let left: [(UInt64, Int16, Bool)] = [(725, -2, true), (0, 0, false), (155, -1, false), (123456125, -3, false)]
    let right: [(UInt64, Int16, Bool)] = [(5, -1, false), (2, 0, false), (4, 0, true), (8, 0, false)]
    for (i, a) in left.enumerated() {
        for (j, b) in right.enumerated() {
            let lhs = NSDecimalNumber(mantissa: a.0, exponent: a.1, isNegative: a.2)
            let rhs = NSDecimalNumber(mantissa: b.0, exponent: b.1, isNegative: b.2)
            let before = [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description]
            let result: NSDecimalNumber = lhs.multiplying(by: rhs)
            r.record("case_\(i)_\(j)", [result.stringValue, result.decimalValue.description] + before + [lhs.stringValue, lhs.decimalValue.description, rhs.stringValue, rhs.decimalValue.description])
        }
    }
}
