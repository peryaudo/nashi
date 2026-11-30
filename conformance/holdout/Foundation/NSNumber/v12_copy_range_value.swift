// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v12_copy_range_value(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 2, length: 3))
    let copied = v.copy() as AnyObject
    r.record("identical", copied === v)
    r.record("isEqual", v.isEqual(copied))
}
