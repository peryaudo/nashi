// SPDX-License-Identifier: Apache-2.0
// Compile probe: the associated type Failure of Subscriber, which is an Error.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriber_Failure(_ r: Recorder) {
    final class Listener: Subscriber {
        typealias Input = String
        typealias Failure = Never
        func receive(subscription: any Subscription) {}
        func receive(_ input: String) -> Subscribers.Demand { fatalError() }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    func needError<E: Error>(_: E.Type) {}
    func failure<T: Subscriber>(_: T.Type) -> T.Failure.Type {
        needError(T.Failure.self)
        return T.Failure.self
    }
    let type: Never.Type = failure(Listener.self)
    _ = type
    r.record("compiles", true)
}
