// SPDX-License-Identifier: Apache-2.0
// Compile probe: the associated type Input of Subscriber.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriber_Input(_ r: Recorder) {
    final class Listener: Subscriber {
        typealias Input = String
        typealias Failure = Never
        func receive(subscription: any Subscription) {}
        func receive(_ input: String) -> Subscribers.Demand { fatalError() }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    func input<T: Subscriber>(_: T.Type) -> T.Input.Type { T.Input.self }
    let type: String.Type = input(Listener.self)
    _ = type
    r.record("compiles", true)
}
