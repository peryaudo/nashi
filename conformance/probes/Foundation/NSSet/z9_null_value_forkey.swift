// SPDX-License-Identifier: Apache-2.0
// Z9: NSNull().value(forKey: x), alone in its probe: an answer, or the call ends the process.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z9_null_value_forkey(_ r: Recorder) {
    let n = NSNull()
    r.record("before", true)
    let v = n.value(forKey: "x")
    r.record("is_nil", v == nil)
    r.record("is_nsnull", v is NSNull)
}
