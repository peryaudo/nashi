// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(on:options:) returns Publishers.ReceiveOn of the publisher and the scheduler, and options defaults to nil.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Publisher_receive_on(_ r: Recorder) {
    func use<P: Publisher, S: Scheduler>(_ publisher: P, _ scheduler: S, _ options: S.SchedulerOptions?) {
        let given: Publishers.ReceiveOn<P, S> = publisher.receive(on: scheduler, options: options)
        let defaulted: Publishers.ReceiveOn<P, S> = publisher.receive(on: scheduler)
        _ = (given, defaulted)
    }
    use(Just(1), ImmediateScheduler.shared, nil)
    r.record("compiles", true)
}
