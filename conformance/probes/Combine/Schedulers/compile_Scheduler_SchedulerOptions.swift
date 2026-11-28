// SPDX-License-Identifier: Apache-2.0
// Compile probe: SchedulerOptions of a scheduler is the type of the optional options of its schedule methods.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_SchedulerOptions(_ r: Recorder) {
    func use<S: Scheduler>(_ scheduler: S, _ options: S.SchedulerOptions?) {
        scheduler.schedule(options: options) {}
    }
    use(ImmediateScheduler.shared, nil)
    r.record("compiles", true)
}
