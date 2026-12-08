// SPDX-License-Identifier: Apache-2.0
// E7: underestimatedCount of a set of three.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e7_underestimated_three(_ r: Recorder) {
    r.record("value", sset(["a", "b", "c"]).underestimatedCount)
}
