// SPDX-License-Identifier: Apache-2.0
// C11: NSCountedSet(set:) with a Swift set of two: count and the counters.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c11_countedset_set_swift(_ r: Recorder) {
    let s = NSCountedSet(set: ["a", "b"])
    r.record("count", s.count)
    r.record("count_for_a", s.count(for: "a"))
    r.record("count_for_b", s.count(for: "b"))
}
