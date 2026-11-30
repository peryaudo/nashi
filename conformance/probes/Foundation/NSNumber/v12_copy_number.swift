// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v12_copy_number(_ r: Recorder) {
    let n = NSNumber(value: Double(2.5))
    let copied = n.copy() as AnyObject
    r.record("identical", copied === n)
    r.record("isEqual", n.isEqual(copied))
}
