// SPDX-License-Identifier: Apache-2.0
// remove(integersIn:) over all members leaves an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_range_everything(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.remove(integersIn: 0..<100)
    r.record("isEmpty", s.isEmpty)
}
