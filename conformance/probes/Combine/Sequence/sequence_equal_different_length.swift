// SPDX-License-Identifier: Apache-2.0
// A sequence publisher is not equal to one of a prefix of its sequence.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_equal_different_length(_ r: Recorder) {
    r.record("equal", [1, 2].publisher == [1].publisher)
}
