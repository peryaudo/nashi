// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the closures still run after a completion.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_value_after_completion(_ r: Recorder) {
    var calls: [String] = []
    let subscriber = AnySubscriber<Int, Never>(receiveValue: { value in
        calls.append("value \(value)")
        return .max(1)
    }, receiveCompletion: { _ in calls.append("completion") })
    subscriber.receive(completion: .finished)
    let demand = subscriber.receive(5)
    subscriber.receive(completion: .finished)
    r.record("calls", calls)
    r.record("max", demand.max)
}
