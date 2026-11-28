// SPDX-License-Identifier: Apache-2.0
// Compile probe: SchedulerTimeType of a scheduler is Strideable and its Stride is SchedulerTimeIntervalConvertible.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_SchedulerTimeType(_ r: Recorder) {
    func use<S: Scheduler>(_ scheduler: S) -> S.SchedulerTimeType {
        let stride: S.SchedulerTimeType.Stride = .milliseconds(500)
        return scheduler.now.advanced(by: stride)
    }
    func strideable<T: Strideable>(_: T.Type) where T.Stride: SchedulerTimeIntervalConvertible {}
    strideable(ImmediateScheduler.SchedulerTimeType.self)
    _ = use(ImmediateScheduler.shared)
    r.record("compiles", true)
}
