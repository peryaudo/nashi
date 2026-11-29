// SPDX-License-Identifier: Apache-2.0
// Compile probe: delay(for:tolerance:scheduler:options:) returns Publishers.Delay of the publisher and the scheduler; tolerance is optional, and tolerance and options default to nil.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Publisher_delay(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ interval: S.SchedulerTimeType.Stride, _ tolerance: S.SchedulerTimeType.Stride?, _ options: S.SchedulerOptions?) {
        let given: Publishers.Delay<P, S> = publisher.delay(for: interval, tolerance: tolerance, scheduler: scheduler, options: options)
        let defaulted: Publishers.Delay<P, S> = publisher.delay(for: interval, scheduler: scheduler)
        let toleranceOnly: Publishers.Delay<P, S> = publisher.delay(for: interval, tolerance: tolerance, scheduler: scheduler)
        _ = (given, defaulted, toleranceOnly)
    }
    use(Just(1), ImmediateScheduler.shared, 1, nil, nil)
    r.record("compiles", true)
}
