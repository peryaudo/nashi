// SPDX-License-Identifier: Apache-2.0
// Matching the failure case gives the error back.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_case_failure_payload(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let completion: Subscribers.Completion<Failed> = .failure(Failed(code: 7))
    switch completion {
    case .finished: r.record("case", "finished")
    case .failure(let error): r.record("case", "failure \(error.code)")
    }
}
