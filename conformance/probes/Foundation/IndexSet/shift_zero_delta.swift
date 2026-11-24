// SPDX-License-Identifier: Apache-2.0
// shift by zero changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_zero_delta(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.shift(startingAt: 3, by: 0)
    r.record("members", Array(s))
}
