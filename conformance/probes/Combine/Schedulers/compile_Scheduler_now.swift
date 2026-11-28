// SPDX-License-Identifier: Apache-2.0
// Compile probe: now is a read-only property of the type SchedulerTimeType.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_now(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let path: KeyPath<S, S.SchedulerTimeType> = \S.now
        _ = path
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
