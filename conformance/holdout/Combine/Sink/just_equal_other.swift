// SPDX-License-Identifier: Apache-2.0
// Two Just publishers are equal when their outputs are.
// The public set observes the same behavior with other inputs in just_equal.
import Combine
import ProbeKit

func probe_Combine_Sink_just_equal_other(_ r: Recorder) {
    r.record("same", Just<String>("hello") == Just<String>("hello"))
    r.record("different", Just<String>("hello") == Just<String>("bye"))
    r.record("not equal", Just<String>("hello") != Just<String>("bye"))
}
