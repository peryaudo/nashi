// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:interval:tolerance:_:) returns any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_after_interval_tolerance(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerTimeType, S.SchedulerTimeType.Stride, S.SchedulerTimeType.Stride, @escaping () -> Void) -> any Cancellable = S.schedule(after:interval:tolerance:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
