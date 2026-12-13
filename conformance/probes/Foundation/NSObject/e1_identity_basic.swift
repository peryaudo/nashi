// SPDX-License-Identifier: Apache-2.0
// E1: isEqual and == of NSObject are identity of two fresh objects.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_e1_identity_basic(_ r: Recorder) {
    let a = NSObject()
    let b = NSObject()
    r.record("a_eq_a", a.isEqual(a))
    r.record("a_eq_b", a.isEqual(b))
    r.record("a_eq_nil", a.isEqual(nil))
    r.record("a_eq_string", a.isEqual("x"))
    r.record("op_eq_self", a == a)
    r.record("op_eq_other", a == b)
    r.record("op_ne_other", a != b)
}
