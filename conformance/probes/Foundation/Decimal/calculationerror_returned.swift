// SPDX-License-Identifier: Apache-2.0
// Each calculation error as a function returns it.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_calculationerror_returned(_ r: Recorder) {
    var one = Decimal(1)
    var two = Decimal(2)
    var zero = Decimal(0)
    var three = Decimal(3)
    var great = Decimal.greatestFiniteMagnitude
    var tiny = Decimal.leastNonzeroMagnitude
    var result = Decimal()
    r.record("noError", NSDecimalAdd(&result, &one, &two, .plain) == .noError)
    r.record("lossOfPrecision", NSDecimalDivide(&result, &one, &three, .plain) == .lossOfPrecision)
    r.record("overflow", NSDecimalMultiply(&result, &great, &great, .plain) == .overflow)
    r.record("underflow", NSDecimalMultiply(&result, &tiny, &tiny, .plain) == .underflow)
    r.record("divideByZero", NSDecimalDivide(&result, &one, &zero, .plain) == .divideByZero)
}
