// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_subtracting_finite_nan_neighbor(_ r: Recorder) {
    let one = NSDecimalNumber(mantissa: 1, exponent: 0, isNegative: false)
    let two = NSDecimalNumber(mantissa: 2, exponent: 0, isNegative: false)
    let forward = one.subtracting(two)
    let reverse = two.subtracting(one)
    r.record("forward", [forward.stringValue, forward.decimalValue.description])
    r.record("reverse", [reverse.stringValue, reverse.decimalValue.description])
    r.record("operands", [one.stringValue, one.decimalValue.description, two.stringValue, two.decimalValue.description])
}
