// SPDX-License-Identifier: Apache-2.0
// Compile probe: ImmediateScheduler is a Scheduler of its time type and of the options Never.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_conformances_ImmediateScheduler(_ r: Recorder) {
    func need<T: Scheduler>(_: T.Type) where T.SchedulerTimeType == ImmediateScheduler.SchedulerTimeType, T.SchedulerOptions == Never {}
    need(ImmediateScheduler.self)
    r.record("compiles", true)
}
