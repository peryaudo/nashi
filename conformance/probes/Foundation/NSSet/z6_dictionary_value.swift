// SPDX-License-Identifier: Apache-2.0
// Z6: an NSDictionary whose value is NSNull(): whether the value read back is NSNull and is NSNull().
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_z6_dictionary_value(_ r: Recorder) {
    let n = NSNull()
    let d = NSDictionary(object: n, forKey: str("k"))
    let v = d.object(forKey: "k")
    r.record("is_nsnull", v is NSNull)
    r.record("identical", same(v, n))
}
