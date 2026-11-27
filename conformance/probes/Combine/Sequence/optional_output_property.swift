// SPDX-License-Identifier: Apache-2.0
// The property output holds what init(_:) was given.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_output_property(_ r: Recorder) {
    r.record("output", Optional<Int>.Publisher(5).output)
}
