// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:interval:_:) takes a date, an interval, and an escaping closure and returns any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_after_interval(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerTimeType, S.SchedulerTimeType.Stride, @escaping () -> Void) -> any Cancellable = S.schedule(after:interval:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
