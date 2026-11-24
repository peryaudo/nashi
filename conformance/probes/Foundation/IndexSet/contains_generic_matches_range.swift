// SPDX-License-Identifier: Apache-2.0
// The generic and Range forms of contains(integersIn:) agree.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_generic_matches_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("closed", s.contains(integersIn: 7...9))
    r.record("halfOpen", s.contains(integersIn: 7..<10))
}
