// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_copy_other_object(_ r: Recorder) {
    let n = NSDateComponents()
    n.month = 8
    let c = n.copy() as! NSDateComponents
    n.month = 9
    r.record("copyMonth", c.month)
    r.record("equal", c.isEqual(n))
}
