// SPDX-License-Identifier: Apache-2.0
// Compile probe: throttle(for:scheduler:latest:) returns Publishers.Throttle of the publisher and the scheduler, and latest has no default.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Publisher_throttle(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ interval: S.SchedulerTimeType.Stride, _ latest: Bool) {
        let given: Publishers.Throttle<P, S> = publisher.throttle(for: interval, scheduler: scheduler, latest: latest)
        _ = given
    }
    use(Just(1), ImmediateScheduler.shared, 1, false)
    r.record("compiles", true)
}
