// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b1_cast_to_nsnumber_double_negative_zero(_ r: Recorder) {
    let x: Double = -0.0
    let cast = x as NSNumber
    r.record("objCType", String(cString: cast.objCType))
    r.record("signMinus", cast.doubleValue.sign == .minus)
    r.record("stringValue", cast.stringValue)
}
