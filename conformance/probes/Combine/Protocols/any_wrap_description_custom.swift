// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of a type-erased subscriber whose wrapped subscriber has a description.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_description_custom(_ r: Recorder) {
    final class Named: Subscriber, CustomStringConvertible {
        typealias Input = Int
        typealias Failure = Never
        let description: String
        init(_ description: String) { self.description = description }
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let erased = AnySubscriber(Named("Zed"))
    r.record("description", erased.description)
}
