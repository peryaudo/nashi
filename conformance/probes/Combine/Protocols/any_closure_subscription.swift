// SPDX-License-Identifier: Apache-2.0
// The subscription closure of a type-erased subscriber gets the subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_subscription(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    var seen: [Bool] = []
    let subscriber = AnySubscriber<Int, Never>(receiveSubscription: { subscription in
        seen.append(subscription.combineIdentifier == link.combineIdentifier)
        subscription.request(.max(2))
    })
    subscriber.receive(subscription: link)
    r.record("sameSubscription", seen)
    r.record("subscriptionCalls", link.calls)
}
