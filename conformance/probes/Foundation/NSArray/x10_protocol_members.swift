// SPDX-License-Identifier: Apache-2.0
// X10: the NSObjectProtocol members of an NSArray of a, b through a protocol-typed constant.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_x10_protocol_members(_ r: Recorder) {
    let a = NSArray(array: ["a", "b"])
    let o: NSObjectProtocol = a
    r.record("is_equal", o.isEqual(NSArray(array: ["a", "b"])))
    r.record("hash_agrees", o.hash == a.hash)
    r.record("is_kind", o.isKind(of: NSArray.self))
    r.record("responds", o.responds(to: #selector(NSArray.object(at:))))
    r.record("is_proxy", o.isProxy())
}
