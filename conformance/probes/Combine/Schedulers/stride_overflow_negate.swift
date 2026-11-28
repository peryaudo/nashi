// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: -Stride(Int.min), as the last step (memo item S13).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_overflow_negate(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("before", true)
    let stride = -Stride(Int.min)
    r.record("returned", true)
    r.record("magnitude", stride.magnitude)
}
