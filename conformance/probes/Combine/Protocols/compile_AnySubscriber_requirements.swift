// SPDX-License-Identifier: Apache-2.0
// Compile probe: the members AnySubscriber has to meet the protocols it conforms to.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_AnySubscriber_requirements(_ r: Recorder) {
    typealias Erased = AnySubscriber<Int, Never>
    let subscription: (Erased) -> (any Subscription) -> Void = Erased.receive(subscription:)
    let value: (Erased, Int) -> Subscribers.Demand = { $0.receive($1) }
    let completion: (Erased) -> (Subscribers.Completion<Never>) -> Void = Erased.receive(completion:)
    let identifier: (Erased) -> CombineIdentifier = { $0.combineIdentifier }
    let description: (Erased) -> String = { $0.description }
    let mirror: (Erased) -> Mirror = { $0.customMirror }
    let playground: (Erased) -> Any = { $0.playgroundDescription }
    _ = (subscription, value, completion, identifier, description, mirror, playground)
    r.record("compiles", true)
}
