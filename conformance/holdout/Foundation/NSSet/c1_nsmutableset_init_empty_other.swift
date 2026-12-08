// SPDX-License-Identifier: Apache-2.0
// C1: NSMutableSet() then add and remove one member: count, allObjects.count, anyObject() nil.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c1_nsmutableset_init_empty_other(_ r: Recorder) {
    let s = NSMutableSet()
    s.add(str("t"))
    s.remove(str("t"))
    r.record("count", s.count)
    r.record("all_count", s.allObjects.count)
    r.record("any_is_nil", s.anyObject() == nil)
}
