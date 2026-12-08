// SPDX-License-Identifier: Apache-2.0
// C2: init(object:) with an NSMutableString: whether anyObject() is the object passed.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c2_object_mutable_string_identity(_ r: Recorder) {
    let m = mstr("a")
    let s = NSSet(object: m)
    r.record("count", s.count)
    r.record("any_is_object", same(s.anyObject(), m))
}
