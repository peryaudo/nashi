// SPDX-License-Identifier: Apache-2.0
// E6: Optional comparisons of NSObject values.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_e6_optional_compare(_ r: Recorder) {
    let a = NSObject()
    let b = NSObject()
    let none: NSObject? = nil
    r.record("some_eq_nil", Optional(a) == nil)
    r.record("some_eq_same", Optional(a) == Optional(a))
    r.record("some_eq_other", Optional(a) == Optional(b))
    r.record("none_eq_nil", none == nil)
    r.record("none_eq_some", none == Optional(a))
}
