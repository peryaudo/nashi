// SPDX-License-Identifier: Apache-2.0
// K6: NSCountedSet(objects: "a", "a"): the counter of a.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k6_countedset_objects_counter(_ r: Recorder) {
    let s = NSCountedSet(objects: "a", "a")
    r.record("count_for_a", s.count(for: "a"))
}
