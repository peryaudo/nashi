// SPDX-License-Identifier: Apache-2.0
// formSymmetricDifference gives what symmetricDifference returns.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_symmetric_difference_matches(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let other = IndexSet(integersIn: 3..<11)
    var c = s
    c.formSymmetricDifference(other)
    r.record("equal", c == s.symmetricDifference(other))
    r.record("members", Array(c))
}
