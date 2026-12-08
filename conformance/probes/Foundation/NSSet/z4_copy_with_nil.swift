// SPDX-License-Identifier: Apache-2.0
// Z4: copy(with: nil) of NSNull(): is NSNull and identical with NSNull().
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z4_copy_with_nil(_ r: Recorder) {
    let n = NSNull()
    let c = n.copy(with: nil)
    r.record("is_nsnull", c is NSNull)
    r.record("identical", (c as AnyObject) === n)
}
