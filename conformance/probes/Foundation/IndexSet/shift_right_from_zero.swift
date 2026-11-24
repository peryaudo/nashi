// SPDX-License-Identifier: Apache-2.0
// shift from zero moves every member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_right_from_zero(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.shift(startingAt: 0, by: 10)
    r.record("members", Array(s))
}
