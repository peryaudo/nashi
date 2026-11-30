// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x5_number_as_nsvalue_other(_ r: Recorder) {
    let n = NSNumber(value: Int16(9))
    let asValue: NSValue = n
    let other: NSValue = NSNumber(value: Float(9))
    r.record("objCTypeViaValue", String(cString: asValue.objCType))
    r.record("objCTypeViaNumber", String(cString: n.objCType))
    r.record("isEqualViaValue", asValue.isEqual(to: other))
}
