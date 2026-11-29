// SPDX-License-Identifier: Apache-2.0
// Compile probe: measureInterval(using:options:) returns Publishers.MeasureInterval of the publisher and the scheduler, and options defaults to nil.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Publisher_measureInterval(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ options: S.SchedulerOptions?) {
        let given: Publishers.MeasureInterval<P, S> = publisher.measureInterval(using: scheduler, options: options)
        let defaulted: Publishers.MeasureInterval<P, S> = publisher.measureInterval(using: scheduler)
        _ = (given, defaulted)
    }
    use(Just(1), ImmediateScheduler.shared, nil)
    r.record("compiles", true)
}
