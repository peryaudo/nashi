// SPDX-License-Identifier: Apache-2.0
// Z9: NSNull().value(forKey: "description"), a key that names an accessor of the receiver:
// the accessor's text or the null object.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z9_null_value_forkey_description(_ r: Recorder) {
    let n = NSNull()
    let v = n.value(forKey: "description")
    r.record("is_nil", v == nil)
    r.record("is_nsnull", v is NSNull)
    r.record("text", v as? String)
}
