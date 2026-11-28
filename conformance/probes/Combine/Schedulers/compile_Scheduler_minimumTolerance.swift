// SPDX-License-Identifier: Apache-2.0
// Compile probe: minimumTolerance is a read-only property of the type SchedulerTimeType.Stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_minimumTolerance(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let path: KeyPath<S, S.SchedulerTimeType.Stride> = \S.minimumTolerance
        _ = path
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
