// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:tolerance:_:) takes a date, a tolerance, and an escaping closure.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_after_tolerance(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerTimeType, S.SchedulerTimeType.Stride, @escaping () -> Void) -> Void = S.schedule(after:tolerance:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
