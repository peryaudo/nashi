// SPDX-License-Identifier: Apache-2.0
// A type-erased subscriber without a completion closure runs no other closure at a completion.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_completion_closure(_ r: Recorder) {
    var calls: [String] = []
    let subscriber = AnySubscriber<Int, Never>(receiveSubscription: { _ in calls.append("subscription") }, receiveValue: { _ in
        calls.append("value")
        return .none
    })
    subscriber.receive(completion: .finished)
    r.record("calls", calls)
}
