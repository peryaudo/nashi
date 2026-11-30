// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p9_range_objCType(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 4, length: 10))
    r.record("objCType", String(cString: v.objCType))
}
