// SPDX-License-Identifier: Apache-2.0
// Q3: whether firstObject and lastObject of a one-member set are that member.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_q3_first_last_one_identity(_ r: Recorder) {
    let m = ms("a")
    let s = NSOrderedSet(object: m)
    r.record("first_is_member", same(s.firstObject, m))
    r.record("last_is_member", same(s.lastObject, m))
}
