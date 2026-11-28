// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride(Int.max) * Stride(2), as the last step (memo item S13).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_overflow_multiply(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("before", true)
    let stride = Stride(Int.max) * Stride(2)
    r.record("returned", true)
    r.record("magnitude", stride.magnitude)
}
