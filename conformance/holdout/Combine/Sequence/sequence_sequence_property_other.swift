// SPDX-License-Identifier: Apache-2.0
// The property sequence holds what init(sequence:) was given.
// The public set observes the same behavior with other inputs in sequence_sequence_property.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_sequence_property_other(_ r: Recorder) {
    r.record("sequence", Publishers.Sequence<[String], Never>(sequence: ["x", "y"]).sequence)
}
