// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p6_nonretained_nil(_ r: Recorder) {
    let v = NSValue(nonretainedObject: nil)
    r.record("isNil", v.nonretainedObjectValue == nil)
    r.record("objCType", String(cString: v.objCType))
}
