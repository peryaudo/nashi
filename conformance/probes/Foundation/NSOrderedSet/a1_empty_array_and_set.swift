// SPDX-License-Identifier: Apache-2.0
// A1: array and set of the empty set: counts.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_a1_empty_array_and_set(_ r: Recorder) {
    let s = NSOrderedSet()
    r.record("array_count", s.array.count)
    r.record("set_count", s.set.count)
}
