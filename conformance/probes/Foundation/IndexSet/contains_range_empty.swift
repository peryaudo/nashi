// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: contains(integersIn:) with an empty range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_range_empty(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("atMember", s.contains(integersIn: 2..<2))
    r.record("inGap", s.contains(integersIn: 5..<5))
}
