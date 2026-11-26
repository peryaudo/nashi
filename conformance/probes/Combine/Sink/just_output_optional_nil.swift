// SPDX-License-Identifier: Apache-2.0
// The output of a Just of an optional may be nil.
import Combine
import ProbeKit

func probe_Combine_Sink_just_output_optional_nil(_ r: Recorder) {
    r.record("nil", Just<Int?>(nil).output)
    r.record("value", Just<Int?>(3).output)
}
