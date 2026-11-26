// SPDX-License-Identifier: Apache-2.0
// Whether a type-erased subscriber without a subscription closure requests from or cancels the subscription.
// The public set observes the same behavior with other inputs in any_closure_no_subscription_closure_with_others.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_subscription_closure_other(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    var values = 0
    let subscriber = AnySubscriber<Int, Never>(receiveValue: { _ in
        values += 1
        return .max(3)
    }, receiveCompletion: { _ in })
    subscriber.receive(subscription: link)
    r.record("subscriptionCalls", link.calls)
    r.record("values", values)
}
