// SPDX-License-Identifier: Apache-2.0
// A type-erased subscriber in a string interpolation uses its description.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_description_interpolation(_ r: Recorder) {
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
    r.record("matches", "\(erased)" == erased.description)
}
