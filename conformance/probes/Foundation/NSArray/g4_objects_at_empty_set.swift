// SPDX-License-Identifier: Apache-2.0
// G4: objects(at:) with an empty set: the count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_g4_objects_at_empty_set(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    r.record("count", a.objects(at: IndexSet()).count)
}
