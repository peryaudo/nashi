// SPDX-License-Identifier: Apache-2.0
// Compile probe: debounce(for:scheduler:options:) returns Publishers.Debounce of the publisher and the scheduler, and options defaults to nil.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Publisher_debounce(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ dueTime: S.SchedulerTimeType.Stride, _ options: S.SchedulerOptions?) {
        let given: Publishers.Debounce<P, S> = publisher.debounce(for: dueTime, scheduler: scheduler, options: options)
        let defaulted: Publishers.Debounce<P, S> = publisher.debounce(for: dueTime, scheduler: scheduler)
        _ = (given, defaulted)
    }
    use(Just(1), ImmediateScheduler.shared, 1, nil)
    r.record("compiles", true)
}
