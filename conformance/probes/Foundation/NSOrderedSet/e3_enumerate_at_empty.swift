// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(at: []): number of calls.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_e3_enumerate_at_empty(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var calls = 0
    s.enumerateObjects(at: IndexSet(), options: []) { _, _, _ in calls += 1 }
    r.record("calls", calls)
}
