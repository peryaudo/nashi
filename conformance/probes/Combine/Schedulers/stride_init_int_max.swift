// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(Int.max) (memo item S1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_int_max(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("magnitude", Stride(Int.max).magnitude)
}
