// SPDX-License-Identifier: Apache-2.0
// shift with a positive delta moves the members at and after the start to the right.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_right_basic(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 7]
    s.shift(startingAt: 2, by: 3)
    r.record("members", Array(s))
}
