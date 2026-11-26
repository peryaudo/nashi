// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the publisher keeps a subscriber alive when nothing refers to the subscriber or to its subscription.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_subscriber_alive_without_subscription_reference(_ r: Recorder) {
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
    let publisher = ObservableObjectPublisher()
    let holder = Holder()
    weak var weakSubscriber: Loose<Void>?
    do {
        let subscriber = Loose<Void>(holder)
        weakSubscriber = subscriber
        publisher.subscribe(subscriber)
    }
    holder.subscription = nil
    r.record("subscriber alive", weakSubscriber != nil)
    withExtendedLifetime((publisher, holder)) {}
}
