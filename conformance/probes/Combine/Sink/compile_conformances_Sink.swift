// SPDX-License-Identifier: Apache-2.0
// Compile probe: Subscribers.Sink is a Subscriber of its two types, a Cancellable, and has a text, a mirror, and a playground description.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_conformances_Sink(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    func need<T: Subscriber & Cancellable & CustomCombineIdentifierConvertible & CustomStringConvertible & CustomReflectable & CustomPlaygroundDisplayConvertible>(_: T.Type) where T.Input == String, T.Failure == Failed {}
    need(Subscribers.Sink<String, Failed>.self)
    r.record("compiles", true)
}
