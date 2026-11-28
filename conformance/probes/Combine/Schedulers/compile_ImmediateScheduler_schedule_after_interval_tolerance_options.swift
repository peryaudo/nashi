// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:interval:tolerance:options:_:) of ImmediateScheduler returns any Cancellable, and its result may be left unused.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_schedule_after_interval_tolerance_options(_ r: Recorder) {
    let function: (ImmediateScheduler) -> (ImmediateScheduler.SchedulerTimeType, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler.SchedulerOptions?, @escaping () -> Void) -> any Cancellable = ImmediateScheduler.schedule(after:interval:tolerance:options:_:)
    _ = function
    let shared = ImmediateScheduler.shared
    shared.schedule(after: shared.now, interval: .seconds(1), tolerance: .seconds(0), options: nil) {}
    r.record("compiles", true)
}
