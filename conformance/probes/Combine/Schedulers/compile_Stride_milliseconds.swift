// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static method milliseconds(_:) of the stride takes an Int and returns a stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_milliseconds(_ r: Recorder) {
    let function: (Int) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.milliseconds(_:)
    _ = function
    r.record("compiles", true)
}
