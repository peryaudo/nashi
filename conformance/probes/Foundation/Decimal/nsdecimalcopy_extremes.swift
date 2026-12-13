// SPDX-License-Identifier: Apache-2.0
// NSDecimalCopy of the extreme magnitudes.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalcopy_extremes(_ r: Recorder) {
    var greatest = Decimal.greatestFiniteMagnitude
    var tiny = Decimal.leastNonzeroMagnitude
    var a = Decimal()
    var b = Decimal()
    NSDecimalCopy(&a, &greatest)
    NSDecimalCopy(&b, &tiny)
    r.record("greatest", a == greatest)
    r.record("tiny", rep(b))
}
