// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:tolerance:options:_:) of ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_schedule_after_tolerance_options(_ r: Recorder) {
    let function: (ImmediateScheduler) -> (ImmediateScheduler.SchedulerTimeType, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler.SchedulerOptions?, @escaping () -> Void) -> Void = ImmediateScheduler.schedule(after:tolerance:options:_:)
    _ = function
    r.record("compiles", true)
}
