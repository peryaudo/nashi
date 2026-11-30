// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b1_cast_to_nsnumber_double_infinity(_ r: Recorder) {
    let x: Double = Double.infinity
    let cast = x as NSNumber
    let made = NSNumber(value: x)
    r.record("castObjCType", String(cString: cast.objCType))
    r.record("madeObjCType", String(cString: made.objCType))
    r.record("castString", cast.stringValue)
    r.record("madeString", made.stringValue)
    r.record("isEqual", cast.isEqual(to: made))
}
