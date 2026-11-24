// SPDX-License-Identifier: Apache-2.0
// shift that starts after the last member changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_start_past_last(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.shift(startingAt: 20, by: 5)
    r.record("right", Array(s))
    s.shift(startingAt: 20, by: -5)
    r.record("left", Array(s))
}
