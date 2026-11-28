// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator - of the stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_minus(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let function: (Stride, Stride) -> Stride = (-)
    _ = function
    r.record("compiles", true)
}
