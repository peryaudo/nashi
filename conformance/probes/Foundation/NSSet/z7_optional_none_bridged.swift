// SPDX-License-Identifier: Apache-2.0
// Z7: an Optional<Int>.none placed in an [Any] and bridged with as NSArray: the element.
import Foundation
import ProbeKit

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_z7_optional_none_bridged(_ r: Recorder) {
    let none: Int? = nil
    let a: [Any] = [none as Any]
    let ns = a as NSArray
    let e = ns.object(at: 0)
    r.record("is_nsnull", e is NSNull)
    r.record("identical", same(e, NSNull()))
}
