// SPDX-License-Identifier: Apache-2.0
// C2: init(object:) with an NSArray: count, whether anyObject() is the object passed.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c2_object_array_identity(_ r: Recorder) {
    let a = NSArray(array: [str("x"), str("y")])
    let s = NSSet(object: a)
    r.record("count", s.count)
    r.record("any_is_object", same(s.anyObject(), a))
}
