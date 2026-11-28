// SPDX-License-Identifier: Apache-2.0
// Compile probe: advanced(by:) of the time type returns a time.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SchedulerTimeType_advanced(_ r: Recorder) {
    let function: (ImmediateScheduler.SchedulerTimeType) -> (ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType = ImmediateScheduler.SchedulerTimeType.advanced(by:)
    _ = function
    r.record("compiles", true)
}
