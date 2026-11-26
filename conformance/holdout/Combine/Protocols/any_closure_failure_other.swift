// SPDX-License-Identifier: Apache-2.0
// The completion closure of a type-erased subscriber gets a failure with its error.
// The public set observes the same behavior with other inputs in any_closure_failure.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_failure_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    var seen: [String] = []
    let subscriber = AnySubscriber<String, Failed>(receiveSubscription: nil, receiveValue: nil, receiveCompletion: { completion in
        switch completion {
        case .finished: seen.append("finished")
        case .failure(let error): seen.append("failure \(error.code)")
        }
    })
    subscriber.receive(completion: .failure(Failed(code: 500)))
    r.record("seen", seen)
}
