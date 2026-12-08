// SPDX-License-Identifier: Apache-2.0
// L6: anyObject() on a set of one member is that member.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l6_any_single(_ r: Recorder) {
    let o = str("solo")
    let s = NSSet(array: [o])
    r.record("identical", same(s.anyObject(), o))
}
