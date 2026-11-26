// SPDX-License-Identifier: Apache-2.0
// The subscription closure of a type-erased subscriber gets the subscription.
// The public set observes the same behavior with other inputs in any_closure_subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_subscription_other(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    var seen: [Bool] = []
    let subscriber = AnySubscriber<String, Never>(receiveSubscription: { subscription in
        seen.append(subscription.combineIdentifier == link.combineIdentifier)
        subscription.request(.unlimited)
        subscription.cancel()
    }, receiveValue: { _ in .none })
    subscriber.receive(subscription: link)
    r.record("sameSubscription", seen)
    r.record("subscriptionCalls", link.calls)
}
