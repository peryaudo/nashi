// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a type-erased subscriber has the identifier of the structure it wraps.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_identifier_struct(_ r: Recorder) {
    struct Plain: Subscriber {
        typealias Input = String
        typealias Failure = Never
        let combineIdentifier = CombineIdentifier()
        func receive(subscription: any Subscription) {}
        func receive(_ input: String) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let wrapped = Plain()
    let erased = AnySubscriber(wrapped)
    r.record("equalsWrapped", erased.combineIdentifier == wrapped.combineIdentifier)
    r.record("stable", erased.combineIdentifier == erased.combineIdentifier)
}
