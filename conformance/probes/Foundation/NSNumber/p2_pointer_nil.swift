// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p2_pointer_nil(_ r: Recorder) {
    let a = NSValue(pointer: nil)
    let b = NSValue(pointer: nil)
    r.record("isNil", a.pointerValue == nil)
    r.record("objCType", String(cString: a.objCType))
    r.record("isEqual", a.isEqual(to: b))
}
