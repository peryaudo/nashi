// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReceiveOn is a Publisher of the upstream Output and Failure, and receive(subscriber:) takes a subscriber of them.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_conformances_ReceiveOn(_ r: Recorder) {
    struct Failed: Error {}
    typealias Tested = Publishers.ReceiveOn<PassthroughSubject<String, Failed>, ImmediateScheduler>
    func need<T: Publisher>(_: T.Type) where T.Output == String, T.Failure == Failed {}
    need(Tested.self)
    func attach<S: Subscriber>(_ publisher: Tested, _ subscriber: S) where S.Input == String, S.Failure == Failed {
        publisher.receive(subscriber: subscriber)
    }
    _ = attach(_:_:) as (Tested, AnySubscriber<String, Failed>) -> Void
    r.record("compiles", true)
}
