// SPDX-License-Identifier: Apache-2.0
// noError from each arithmetic function on small operands.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_calculationerror_noerror_cases(_ r: Recorder) {
    var a = Decimal(6)
    var b = Decimal(2)
    var result = Decimal()
    r.record("add", NSDecimalAdd(&result, &a, &b, .plain) == .noError)
    r.record("subtract", NSDecimalSubtract(&result, &a, &b, .plain) == .noError)
    r.record("multiply", NSDecimalMultiply(&result, &a, &b, .plain) == .noError)
    r.record("divide", NSDecimalDivide(&result, &a, &b, .plain) == .noError)
    r.record("power", NSDecimalPower(&result, &a, 2, .plain) == .noError)
    r.record("shift", NSDecimalMultiplyByPowerOf10(&result, &a, 1, .plain) == .noError)
    r.record("normalize", NSDecimalNormalize(&a, &b, .plain) == .noError)
}
