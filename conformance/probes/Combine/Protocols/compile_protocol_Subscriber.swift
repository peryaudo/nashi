// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class conforms to Subscriber, which inherits CustomCombineIdentifierConvertible and has the primary associated types Input and Failure.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_protocol_Subscriber(_ r: Recorder) {
    final class Listener: Subscriber {
        typealias Input = String
        typealias Failure = Never
        func receive(subscription: any Subscription) {}
        func receive(_ input: String) -> Subscribers.Demand { fatalError() }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    func needIdentifier<T: CustomCombineIdentifierConvertible>(_: T.Type) {}
    func need<T: Subscriber>(_: T.Type) { needIdentifier(T.self) }
    func take(_ subscriber: some Subscriber<String, Never>) {}
    need(Listener.self)
    take(Listener())
    r.record("compiles", true)
}
