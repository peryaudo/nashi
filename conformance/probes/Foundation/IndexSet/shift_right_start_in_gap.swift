// SPDX-License-Identifier: Apache-2.0
// shift that starts in a gap moves only the later ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_right_start_in_gap(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.shift(startingAt: 5, by: 2)
    r.record("members", Array(s))
}
