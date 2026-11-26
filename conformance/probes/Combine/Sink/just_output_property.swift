// SPDX-License-Identifier: Apache-2.0
// The output property is the value Just was made with.
import Combine
import ProbeKit

func probe_Combine_Sink_just_output_property(_ r: Recorder) {
    let just = Just<Int>(5)
    r.record("output", just.output)
}
