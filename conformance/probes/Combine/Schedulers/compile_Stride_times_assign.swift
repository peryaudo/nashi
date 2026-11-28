// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator *= of the stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_times_assign(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let function: (inout Stride, Stride) -> Void = (*=)
    _ = function
    r.record("compiles", true)
}
