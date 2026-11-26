// SPDX-License-Identifier: Apache-2.0
// Two Just publishers of nil are equal, and nil differs from a value.
import Combine
import ProbeKit

func probe_Combine_Sink_just_equal_optional_nil(_ r: Recorder) {
    r.record("nil and nil", Just<Int?>(nil) == Just<Int?>(nil))
    r.record("nil and value", Just<Int?>(nil) == Just<Int?>(0))
}
