// SPDX-License-Identifier: Apache-2.0
// Z8: JSONSerialization.jsonObject(with:) of [null]: whether the element is NSNull and is NSNull().
import Foundation
import ProbeKit

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_z8_json_null(_ r: Recorder) {
    let data = Data("[null]".utf8)
    let o = try? JSONSerialization.jsonObject(with: data)
    let e = (o as? NSArray)?.firstObject
    r.record("is_nsnull", e is NSNull)
    r.record("identical", same(e, NSNull()))
}
