// SPDX-License-Identifier: Apache-2.0
// Z4: copy() of NSNull(): is NSNull and identical with NSNull().
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z4_copy(_ r: Recorder) {
    let n = NSNull()
    let c = n.copy()
    r.record("is_nsnull", c is NSNull)
    r.record("identical", (c as AnyObject) === n)
}
