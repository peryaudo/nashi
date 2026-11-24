// SPDX-License-Identifier: Apache-2.0
// Inserting a member again does not change count.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_after_duplicate_insert(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(7)
    s.insert(integersIn: 1..<4)
    r.record("count", s.count)
}
