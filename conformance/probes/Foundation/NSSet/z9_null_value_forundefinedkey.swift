// SPDX-License-Identifier: Apache-2.0
// Z9: NSNull().value(forUndefinedKey: "missing") called directly, alone in its probe: the null
// object, nil, or the call ends the process. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z9_null_value_forundefinedkey(_ r: Recorder) {
    let n = NSNull()
    r.record("before", true)
    let v = n.value(forUndefinedKey: "missing")
    r.record("is_nil", v == nil)
    r.record("is_nsnull", v is NSNull)
}
