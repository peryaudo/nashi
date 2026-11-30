// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t6_bool_true_vs_int8_one(_ r: Recorder) {
    let b = NSNumber(value: true)
    let i = NSNumber(value: Int8(1))
    r.record("boolObjCType", String(cString: b.objCType))
    r.record("intObjCType", String(cString: i.objCType))
    r.record("boolString", b.stringValue)
    r.record("intString", i.stringValue)
    r.record("equal", b == i)
    r.record("identical", b === i)
}
