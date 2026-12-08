// SPDX-License-Identifier: Apache-2.0
// P3: whether the members of copy() are the receiver's members.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_p3_copy_members_identity(_ r: Recorder) {
    let a = ms("a"), b = ms("b")
    let s = NSOrderedSet(array: [a, b])
    let c = s.copy() as! NSOrderedSet
    r.record("same", [same(c.object(at: 0), a), same(c.object(at: 1), b)])
}
