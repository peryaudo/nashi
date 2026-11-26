// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the playground description of a type-erased subscriber that wraps a subscriber.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_playground_description(_ r: Recorder) {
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
    let shown = erased.playgroundDescription
    r.record("isString", shown is String)
    r.record("equalsDescription", (shown as? String) == erased.description)
    r.record("text", String(describing: shown))
}
