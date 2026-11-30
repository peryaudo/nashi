// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t6_bool_false_vs_int_zero(_ r: Recorder) {
    let b = NSNumber(value: false)
    let i = NSNumber(value: Int(0))
    r.record("boolObjCType", String(cString: b.objCType))
    r.record("intObjCType", String(cString: i.objCType))
    r.record("boolString", b.stringValue)
    r.record("intString", i.stringValue)
    r.record("equal", b == i)
    r.record("identical", b === i)
}
