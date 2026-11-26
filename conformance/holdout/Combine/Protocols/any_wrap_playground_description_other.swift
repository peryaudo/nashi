// SPDX-License-Identifier: Apache-2.0
// The playground description of a type-erased subscriber that wraps a subscriber.
// The public set observes the same behavior with other inputs in any_wrap_playground_description.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_playground_description_other(_ r: Recorder) {
    final class Named: Subscriber, CustomStringConvertible {
        typealias Input = Int
        typealias Failure = Never
        let description: String
        init(_ description: String) { self.description = description }
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let erased = AnySubscriber(Named("Quux 7"))
    let shown = erased.playgroundDescription
    r.record("isString", shown is String)
    r.record("equalsDescription", (shown as? String) == erased.description)
    r.record("text", String(describing: shown))
}
