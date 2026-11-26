// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether an attached subscriber that nothing else refers to stays alive while its subscription is referred to.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_keeps_subscriber_alive(_ r: Recorder) {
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
    r.record("subscriber alive", weakSubscriber != nil)
    withExtendedLifetime((publisher, holder)) {}
}
