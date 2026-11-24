// SPDX-License-Identifier: Apache-2.0
// count(in:) with ranges without a lower bound counts from the first member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_generic_partial_through(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("through3", s.count(in: ...3))
    r.record("upTo3", s.count(in: ..<3))
    r.record("upTo0", s.count(in: ..<0))
}
