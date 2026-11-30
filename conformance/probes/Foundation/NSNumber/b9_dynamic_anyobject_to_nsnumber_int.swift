// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b9_dynamic_anyobject_to_nsnumber_int(_ r: Recorder) {
    let x: Int = 42
    let n = (x as AnyObject) as? NSNumber
    r.record("nonNil", n != nil)
    r.record("objCType", n.map { String(cString: $0.objCType) })
    r.record("stringValue", n.map { $0.stringValue })
}
