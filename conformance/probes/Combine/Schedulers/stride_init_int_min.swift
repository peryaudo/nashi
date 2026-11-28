// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(Int.min), as the last step (memo item S1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_int_min(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("before", true)
    r.record("magnitude", Stride(Int.min).magnitude)
}
