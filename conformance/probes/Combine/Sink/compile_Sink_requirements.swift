// SPDX-License-Identifier: Apache-2.0
// Compile probe: the members of Subscribers.Sink that its conformances require.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Sink_requirements(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    typealias Sink = Subscribers.Sink<Int, Failed>
    let subscription: (Sink) -> (any Subscription) -> Void = Sink.receive(subscription:)
    let value: (Sink) -> (Int) -> Subscribers.Demand = Sink.receive(_:)
    let completion: (Sink) -> (Subscribers.Completion<Failed>) -> Void = Sink.receive(completion:)
    let cancel: (Sink) -> () -> Void = Sink.cancel
    let description: (Sink) -> String = { $0.description }
    let mirror: (Sink) -> Mirror = { $0.customMirror }
    let playground: (Sink) -> Any = { $0.playgroundDescription }
    _ = (subscription, value, completion, cancel, description, mirror, playground)
    r.record("compiles", true)
}
