// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(options:_:) takes optional options and an escaping closure.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule_options(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (S.SchedulerOptions?, @escaping () -> Void) -> Void = S.schedule(options:_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
