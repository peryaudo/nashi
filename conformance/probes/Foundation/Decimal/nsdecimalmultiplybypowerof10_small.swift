// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiplyByPowerOf10 by a small power (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalmultiplybypowerof10_small(_ r: Recorder) {
    var number = Decimal(string: "12.5", locale: Locale(identifier: "en_US_POSIX"))!
    var result = Decimal(42)
    let power: Int16 = -3
    let e = NSDecimalMultiplyByPowerOf10(&result, &number, power, .plain)
    r.record("error", Int(e.rawValue))
    r.record("result", result.description)
    r.record("exponent", result.exponent)
}
