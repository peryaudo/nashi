// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b1_cast_to_nsnumber_double_nan(_ r: Recorder) {
    let x: Double = Double.nan
    let cast = x as NSNumber
    r.record("objCType", String(cString: cast.objCType))
    r.record("isNaN", cast.doubleValue.isNaN)
}
