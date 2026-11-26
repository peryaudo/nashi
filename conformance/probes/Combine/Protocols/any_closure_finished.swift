// SPDX-License-Identifier: Apache-2.0
// The completion closure of a type-erased subscriber gets a normal completion.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_finished(_ r: Recorder) {
    var seen: [String] = []
    let subscriber = AnySubscriber<Int, Never>(receiveCompletion: { completion in
        seen.append(completion == .finished ? "finished" : "other")
    })
    subscriber.receive(completion: .finished)
    r.record("seen", seen)
}
