// SPDX-License-Identifier: Apache-2.0
// E5: underestimatedCount of a set of 3 members.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_e5_underestimated_count_3(_ r: Recorder) {
    let s = oset(["a", "b", "c"])
    r.record("underestimated", s.underestimatedCount)
    r.record("count", s.count)
}
