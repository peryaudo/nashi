// SPDX-License-Identifier: Apache-2.0
// C1: NSMutableSet(): count, allObjects.count, whether anyObject() is nil.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c1_nsmutableset_init_empty(_ r: Recorder) {
    let s = NSMutableSet()
    r.record("count", s.count)
    r.record("all_count", s.allObjects.count)
    r.record("any_is_nil", s.anyObject() == nil)
}
