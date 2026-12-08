// SPDX-License-Identifier: Apache-2.0
// C1: the empty NSOrderedSet.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c1_immutable_empty(_ r: Recorder) {
    let s = NSOrderedSet()
    r.record("count", s.count)
    r.record("first_nil", s.firstObject == nil)
    r.record("last_nil", s.lastObject == nil)
    r.record("is_mutable", s.isKind(of: NSMutableOrderedSet.self))
}
