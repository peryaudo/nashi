// SPDX-License-Identifier: Apache-2.0
// contains(integersIn:) with a range is true when one run holds all of it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_range_within_run(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("inside", s.contains(integersIn: 1..<4))
    r.record("exact", s.contains(integersIn: 7..<10))
}
