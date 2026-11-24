// SPDX-License-Identifier: Apache-2.0
// shift on an empty set leaves it empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_empty_set(_ r: Recorder) {
    var s = IndexSet()
    s.shift(startingAt: 0, by: 3)
    r.record("isEmpty", s.isEmpty)
}
