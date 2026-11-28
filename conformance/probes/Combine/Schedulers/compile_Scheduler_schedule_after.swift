// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(after:_:) takes a date and an escaping closure.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_after(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerTimeType, @escaping () -> Void) -> Void = S.schedule(after:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
