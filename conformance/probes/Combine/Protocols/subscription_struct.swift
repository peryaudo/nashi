// SPDX-License-Identifier: Apache-2.0
// A structure that conforms to Subscription and stores its identifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscription_struct(_ r: Recorder) {
    final class Calls {
        var list: [String] = []
    }
    struct Token: Subscription {
        let calls: Calls
        let combineIdentifier = CombineIdentifier()
        func request(_ demand: Subscribers.Demand) { calls.list.append("request") }
        func cancel() { calls.list.append("cancel") }
    }
    let calls = Calls()
    let token = Token(calls: calls)
    let subscription: any Subscription = token
    subscription.request(.max(1))
    subscription.cancel()
    r.record("calls", calls.list)
    r.record("identifierKept", subscription.combineIdentifier == token.combineIdentifier)
}
