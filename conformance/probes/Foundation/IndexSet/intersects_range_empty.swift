// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) is false for an empty range and on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_range_empty(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("emptyRange", s.intersects(integersIn: 2..<2))
    r.record("emptySet", IndexSet().intersects(integersIn: 0..<10))
}
