// SPDX-License-Identifier: Apache-2.0
// Z9: NSNull().value(forKey:) with another key.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z9_null_value_forkey_other(_ r: Recorder) {
    let n = NSNull()
    let v = n.value(forKey: "count")
    r.record("is_nil", v == nil)
    r.record("is_nsnull", v is NSNull)
}
