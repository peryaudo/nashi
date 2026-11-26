// SPDX-License-Identifier: Apache-2.0
// Whether the closures still run after a completion.
// The public set observes the same behavior with other inputs in any_closure_value_after_completion.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_value_after_failure(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    var calls: [String] = []
    let subscriber = AnySubscriber<Int, Failed>(receiveValue: { value in
        calls.append("value \(value)")
        return .max(3)
    }, receiveCompletion: { _ in calls.append("completion") })
    subscriber.receive(completion: .failure(Failed(code: 2)))
    let demand = subscriber.receive(60)
    subscriber.receive(completion: .failure(Failed(code: 3)))
    r.record("calls", calls)
    r.record("max", demand.max)
}
