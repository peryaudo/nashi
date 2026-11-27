// SPDX-License-Identifier: Apache-2.0
// Two sequence publishers of different sequences are not equal.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_equal_different_elements(_ r: Recorder) {
    r.record("equal", [1, 2].publisher == [1, 3].publisher)
    r.record("not equal", [1, 2].publisher != [1, 3].publisher)
}
