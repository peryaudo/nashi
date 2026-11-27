// SPDX-License-Identifier: Apache-2.0
// The property output is nil for a publisher made of nil.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_output_property_nil(_ r: Recorder) {
    r.record("output", Optional<Int>.Publisher(nil).output)
}
