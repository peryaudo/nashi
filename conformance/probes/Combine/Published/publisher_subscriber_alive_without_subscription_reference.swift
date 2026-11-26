// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the property keeps a subscriber alive when nothing refers to the subscriber or to its subscription.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_subscriber_alive_without_subscription_reference(_ r: Recorder) {
    final class Holder {
        var subscription: (any Subscription)?
    }
    final class Loose<Input>: Subscriber {
        typealias Failure = Never
        weak var holder: Holder?
        init(_ holder: Holder) {
            self.holder = holder
        }
        func receive(subscription: any Subscription) {
            holder?.subscription = subscription
            subscription.request(.unlimited)
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            .none
        }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    let holder = Holder()
    weak var weakSubscriber: Loose<Int>?
    do {
        let subscriber = Loose<Int>(holder)
        weakSubscriber = subscriber
        model.$number.subscribe(subscriber)
    }
    holder.subscription = nil
    r.record("subscriber alive", weakSubscriber != nil)
    withExtendedLifetime((model, holder)) {}
}
