// SPDX-License-Identifier: Apache-2.0
// shift with a negative delta drops the members it moves over.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_left_deletes(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 5, 10]
    s.shift(startingAt: 4, by: -2)
    r.record("members", Array(s))
}
