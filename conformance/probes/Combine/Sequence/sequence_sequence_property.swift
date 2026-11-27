// SPDX-License-Identifier: Apache-2.0
// The property sequence holds what init(sequence:) was given.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_sequence_property(_ r: Recorder) {
    r.record("sequence", Publishers.Sequence<[Int], Never>(sequence: [1, 2, 3]).sequence)
}
