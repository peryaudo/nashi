// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:tolerance:options:_:) takes a date, a tolerance, optional options, and an escaping closure.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_after_tolerance_options(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerTimeType, S.SchedulerTimeType.Stride, S.SchedulerOptions?, @escaping () -> Void) -> Void = S.schedule(after:tolerance:options:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
