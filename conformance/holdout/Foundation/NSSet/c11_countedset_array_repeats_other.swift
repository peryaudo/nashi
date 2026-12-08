// SPDX-License-Identifier: Apache-2.0
// C11: NSCountedSet(array:) with x, x, y, z, x, z: count and the counters.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c11_countedset_array_repeats_other(_ r: Recorder) {
    let s = NSCountedSet(array: [str("x"), str("x"), str("y"), str("z"), str("x"), str("z")])
    r.record("count", s.count)
    r.record("count_for_x", s.count(for: "x"))
    r.record("count_for_z", s.count(for: "z"))
}
