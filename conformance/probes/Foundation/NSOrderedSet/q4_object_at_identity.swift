// SPDX-License-Identifier: Apache-2.0
// Q4: whether object(at:) and the subscript give the same object.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_q4_object_at_identity(_ r: Recorder) {
    let s = NSOrderedSet(array: [ms("a"), ms("b")])
    r.record("same", same(s.object(at: 1), s[1] as AnyObject))
}
