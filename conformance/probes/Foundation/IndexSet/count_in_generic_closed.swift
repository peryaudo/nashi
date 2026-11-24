// SPDX-License-Identifier: Apache-2.0
// count(in:) with a closed range includes the upper bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_generic_closed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("count", s.count(in: 2...9))
    r.record("single", s.count(in: 13...13))
}
