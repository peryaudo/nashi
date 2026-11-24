// SPDX-License-Identifier: Apache-2.0
// shift with a negative delta deletes the members that lie just before the start.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_left_overwrites_members(_ r: Recorder) {
    var s: IndexSet = [0, 1, 2, 3, 6, 7]
    s.shift(startingAt: 3, by: -2)
    r.record("members", Array(s))
}
