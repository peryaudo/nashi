// SPDX-License-Identifier: Apache-2.0
// The text of a type-erased subscriber whose wrapped subscriber has a description.
// The public set observes the same behavior with other inputs in any_wrap_description_custom.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_description_custom_other(_ r: Recorder) {
    final class Named: Subscriber, CustomStringConvertible {
        typealias Input = Int
        typealias Failure = Never
        let description: String
        init(_ description: String) { self.description = description }
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let erased = AnySubscriber(Named("another name, with spaces"))
    r.record("description", erased.description)
}
