// SPDX-License-Identifier: Apache-2.0
// Compile probe: distance(to:) of the time type returns a stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SchedulerTimeType_distance(_ r: Recorder) {
    let function: (ImmediateScheduler.SchedulerTimeType) -> (ImmediateScheduler.SchedulerTimeType) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.distance(to:)
    _ = function
    r.record("compiles", true)
}
