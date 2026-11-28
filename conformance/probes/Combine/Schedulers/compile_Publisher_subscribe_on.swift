// SPDX-License-Identifier: Apache-2.0
// Compile probe: subscribe(on:options:) returns Publishers.SubscribeOn of the publisher and the scheduler, and options defaults to nil.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Publisher_subscribe_on(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ options: S.SchedulerOptions?) {
        let given: Publishers.SubscribeOn<P, S> = publisher.subscribe(on: scheduler, options: options)
        let defaulted: Publishers.SubscribeOn<P, S> = publisher.subscribe(on: scheduler)
        _ = (given, defaulted)
    }
    use(Just(1), ImmediateScheduler.shared, nil)
    r.record("compiles", true)
}
