// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:interval:tolerance:options:_:) returns any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_after_interval_tolerance_options(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerTimeType, S.SchedulerTimeType.Stride, S.SchedulerTimeType.Stride, S.SchedulerOptions?, @escaping () -> Void) -> any Cancellable = S.schedule(after:interval:tolerance:options:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
