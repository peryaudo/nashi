// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiplyByPowerOf10 of 1 by 127 (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalmultiplybypowerof10_127(_ r: Recorder) {
    var number = Decimal(1)
    var result = Decimal(42)
    let power: Int16 = 127
    let e = NSDecimalMultiplyByPowerOf10(&result, &number, power, .plain)
    r.record("error", Int(e.rawValue))
    r.record("result", result.description)
    r.record("exponent", result.exponent)
}
