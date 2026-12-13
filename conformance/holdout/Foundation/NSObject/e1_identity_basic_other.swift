// SPDX-License-Identifier: Apache-2.0
// E1: as e1_identity_basic, with subclass instances and a number.
import Foundation
import ProbeKit

private final class E1Sub: NSObject {}

func probe_Foundation_NSObject_e1_identity_basic_other(_ r: Recorder) {
    let a = E1Sub()
    let b = E1Sub()
    let n = NSObject()
    r.record("a_eq_a", a.isEqual(a))
    r.record("a_eq_b", a.isEqual(b))
    r.record("a_eq_plain", a.isEqual(n))
    r.record("a_eq_nil", a.isEqual(nil))
    r.record("a_eq_number", a.isEqual(NSNumber(value: 1)))
    r.record("op_eq_self", a == a)
    r.record("op_ne_other", a != b)
}
