// SPDX-License-Identifier: Apache-2.0
// Z7: NSNull() as Any as? Int and as? String: is nil.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z7_any_as_int_string(_ r: Recorder) {
    let x: Any = NSNull()
    r.record("int_is_nil", (x as? Int) == nil)
    r.record("string_is_nil", (x as? String) == nil)
}
