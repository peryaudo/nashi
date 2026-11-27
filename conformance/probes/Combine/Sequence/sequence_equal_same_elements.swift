// SPDX-License-Identifier: Apache-2.0
// Two sequence publishers of equal sequences are equal.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_equal_same_elements(_ r: Recorder) {
    r.record("equal", [1, 2, 3].publisher == [1, 2, 3].publisher)
}
