// SPDX-License-Identifier: Apache-2.0
// first follows the removal of the smallest member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_first_after_remove(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.remove(1)
    r.record("first", s.first)
    s.remove(integersIn: 0..<5)
    r.record("firstAfterRange", s.first)
}
