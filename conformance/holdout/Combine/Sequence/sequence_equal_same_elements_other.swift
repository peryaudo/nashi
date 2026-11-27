// SPDX-License-Identifier: Apache-2.0
// Two sequence publishers of equal sequences are equal.
// The public set observes the same behavior with other inputs in sequence_equal_same_elements.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_equal_same_elements_other(_ r: Recorder) {
    r.record("equal", ["a"].publisher == ["a"].publisher)
}
