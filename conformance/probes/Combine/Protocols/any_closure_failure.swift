// SPDX-License-Identifier: Apache-2.0
// The completion closure of a type-erased subscriber gets a failure with its error.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_failure(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    var seen: [String] = []
    let subscriber = AnySubscriber<Int, Failed>(receiveCompletion: { completion in
        switch completion {
        case .finished: seen.append("finished")
        case .failure(let error): seen.append("failure \(error.code)")
        }
    })
    subscriber.receive(completion: .failure(Failed(code: 13)))
    r.record("seen", seen)
}
