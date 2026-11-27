// SPDX-License-Identifier: Apache-2.0
// The property output holds what init(_:) was given.
// The public set observes the same behavior with other inputs in optional_output_property.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_output_property_other(_ r: Recorder) {
    r.record("output", Optional<String>.Publisher("a").output)
}
