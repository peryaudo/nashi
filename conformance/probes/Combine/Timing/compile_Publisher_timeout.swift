// SPDX-License-Identifier: Apache-2.0
// Compile probe: timeout(_:scheduler:options:customError:) returns Publishers.Timeout of the publisher and the scheduler; options and customError default to nil and customError returns the publisher's Failure.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Publisher_timeout(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ interval: S.SchedulerTimeType.Stride, _ options: S.SchedulerOptions?, _ customError: (() -> P.Failure)?) {
        let given: Publishers.Timeout<P, S> = publisher.timeout(interval, scheduler: scheduler, options: options, customError: customError)
        let defaulted: Publishers.Timeout<P, S> = publisher.timeout(interval, scheduler: scheduler)
        _ = (given, defaulted)
    }
    use(Just(1), ImmediateScheduler.shared, 1, nil, nil)
    r.record("compiles", true)
}
