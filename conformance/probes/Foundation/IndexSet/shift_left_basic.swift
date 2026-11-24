// SPDX-License-Identifier: Apache-2.0
// shift with a negative delta moves the members at and after the start to the left.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_left_basic(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 7, 8]
    s.shift(startingAt: 7, by: -2)
    r.record("members", Array(s))
}
