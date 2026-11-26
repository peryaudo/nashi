// SPDX-License-Identifier: Apache-2.0
// A type-erased subscriber made of closures receives the empty subscription and requests from it.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_with_any_subscriber(_ r: Recorder) {
    var events: [String] = []
    let subscriber = AnySubscriber<Int, Never>(receiveSubscription: { subscription in
        events.append("subscription")
        subscription.request(.unlimited)
    }, receiveValue: { value in
        events.append("value \(value)")
        return .none
    }, receiveCompletion: { _ in events.append("completion") })
    subscriber.receive(subscription: Subscriptions.empty)
    r.record("events", events)
}
