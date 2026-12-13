// SPDX-License-Identifier: Apache-2.0
// Which functions report lossOfPrecision when digits are dropped.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_calculationerror_lossofprecision_cases(_ r: Recorder) {
    var a = dec("12345678901234567891")
    var big = dec("1e38")
    var five = Decimal(5)
    var result = Decimal()
    r.record("add", NSDecimalAdd(&result, &big, &five, .down) == .lossOfPrecision)
    r.record("multiply", NSDecimalMultiply(&result, &a, &a, .down) == .lossOfPrecision)
    r.record("power", NSDecimalPower(&result, &a, 2, .down) == .lossOfPrecision)
    var x = dec("1e30")
    var y = dec("1e-30")
    r.record("normalize", NSDecimalNormalize(&x, &y, .down) == .lossOfPrecision)
}
