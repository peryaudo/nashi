// SPDX-License-Identifier: Apache-2.0
// Compile probe: ImmediateScheduler.SchedulerTimeType.Stride is a structure, the type of minimumTolerance.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_type_Stride(_ r: Recorder) {
    let stride: ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.shared.minimumTolerance
    _ = stride
    r.record("compiles", true)
}
