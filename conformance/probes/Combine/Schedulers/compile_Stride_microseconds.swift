// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static method microseconds(_:) of the stride takes an Int and returns a stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_microseconds(_ r: Recorder) {
    let function: (Int) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.microseconds(_:)
    _ = function
    r.record("compiles", true)
}
