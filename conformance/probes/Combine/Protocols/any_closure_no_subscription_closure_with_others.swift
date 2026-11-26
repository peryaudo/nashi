// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a type-erased subscriber that has a value and a completion closure
// but no subscription closure requests from or cancels the subscription, or runs the value closure.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_subscription_closure_with_others(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    var values = 0
    let subscriber = AnySubscriber<String, Never>(receiveValue: { _ in
        values += 1
        return .unlimited
    }, receiveCompletion: { _ in })
    subscriber.receive(subscription: link)
    r.record("subscriptionCalls", link.calls)
    r.record("values", values)
}
