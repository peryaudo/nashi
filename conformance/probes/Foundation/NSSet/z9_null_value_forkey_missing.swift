// SPDX-License-Identifier: Apache-2.0
// Z9: NSNull().value(forKey: "missing"), one step short of value(forUndefinedKey: "missing"):
// the same receiver and key through the public lookup.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z9_null_value_forkey_missing(_ r: Recorder) {
    let n = NSNull()
    let v = n.value(forKey: "missing")
    r.record("is_nil", v == nil)
    r.record("is_nsnull", v is NSNull)
}
