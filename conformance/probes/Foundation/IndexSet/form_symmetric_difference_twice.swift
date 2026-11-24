// SPDX-License-Identifier: Apache-2.0
// Applying formSymmetricDifference twice with the same set restores the receiver.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_symmetric_difference_twice(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let other: IndexSet = [2, 5, 13, 20]
    s.formSymmetricDifference(other)
    r.record("once", Array(s))
    s.formSymmetricDifference(other)
    r.record("twice", Array(s))
}
