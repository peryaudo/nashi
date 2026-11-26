// SPDX-License-Identifier: Apache-2.0
// Two Just publishers are equal when their outputs are.
import Combine
import ProbeKit

func probe_Combine_Sink_just_equal(_ r: Recorder) {
    r.record("same", Just<Int>(5) == Just<Int>(5))
    r.record("different", Just<Int>(5) == Just<Int>(6))
    r.record("not equal", Just<Int>(5) != Just<Int>(6))
}
