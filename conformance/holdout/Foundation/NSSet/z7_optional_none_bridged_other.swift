// SPDX-License-Identifier: Apache-2.0
// Z7: an Optional<String>.none placed in an [Any] and bridged with as NSArray: the element.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_z7_optional_none_bridged_other(_ r: Recorder) {
    let none: String? = nil
    let a: [Any] = [str("x"), none as Any]
    let ns = a as NSArray
    let e = ns.object(at: 1)
    r.record("is_nsnull", e is NSNull)
    r.record("identical", same(e, NSNull()))
}
