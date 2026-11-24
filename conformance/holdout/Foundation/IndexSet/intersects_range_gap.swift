// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) is false for a range in a gap or past the last member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_range_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("gap", s.intersects(integersIn: 5..<7))
    r.record("past", s.intersects(integersIn: 14..<50))
    r.record("before", s.intersects(integersIn: 0..<1))
}
