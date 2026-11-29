// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Throttle is a Publisher whose Output is the upstream's and whose Failure is the upstream's, and receive(subscriber:) takes a subscriber of them.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_conformances_Throttle(_ r: Recorder) {
    struct Failed: Error {}
    typealias Tested = Publishers.Throttle<PassthroughSubject<String, Failed>, ImmediateScheduler>
    func need<T: Publisher>(_: T.Type) where T.Output == String, T.Failure == Failed {}
    need(Tested.self)
    let output: Tested.Output.Type = String.self
    let failure: Tested.Failure.Type = Failed.self
    func attach<S: Subscriber>(_ publisher: Tested, _ subscriber: S) where S.Input == String, S.Failure == Failed {
        publisher.receive(subscriber: subscriber)
    }
    _ = attach(_:_:) as (Tested, AnySubscriber<String, Failed>) -> Void
    _ = (output, failure)
    r.record("compiles", true)
}
