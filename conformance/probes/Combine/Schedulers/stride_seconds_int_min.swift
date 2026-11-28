// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride.seconds(Int.min), as the last step (memo item S8).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_seconds_int_min(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("before", true)
    let stride = Stride.seconds(Int.min)
    r.record("returned", true)
    r.record("magnitude", stride.magnitude)
}
