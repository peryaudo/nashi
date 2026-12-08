// SPDX-License-Identifier: Apache-2.0
// C2: init(array:) with two equal NSMutableStrings: which one the set holds.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_c2_array_which_object_kept(_ r: Recorder) {
    let first = ms("x"), second = ms("x")
    let s = NSOrderedSet(array: [first, second])
    r.record("count", s.count)
    r.record("is_first", same(s.object(at: 0), first))
    r.record("is_second", same(s.object(at: 0), second))
}
