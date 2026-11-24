// SPDX-License-Identifier: Apache-2.0
// contains(_:) is true for members and false in a gap.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_member(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("member", s.contains(8))
    r.record("gap", s.contains(5))
}
