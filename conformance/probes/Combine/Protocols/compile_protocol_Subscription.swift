// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class conforms to Subscription, which inherits Cancellable and CustomCombineIdentifierConvertible.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_protocol_Subscription(_ r: Recorder) {
    final class Link: Subscription {
        func request(_ demand: Subscribers.Demand) {}
        func cancel() {}
    }
    func needBoth<T: Cancellable & CustomCombineIdentifierConvertible>(_: T.Type) {}
    func need<T: Subscription>(_: T.Type) { needBoth(T.self) }
    need(Link.self)
    r.record("compiles", true)
}
