// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static method seconds(_:) of the stride takes an Double and returns a stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_seconds_double(_ r: Recorder) {
    let function: (Double) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.seconds(_:)
    _ = function
    r.record("compiles", true)
}
