// SPDX-License-Identifier: Apache-2.0
// Matching the failure case gives the error back.
// The public set observes the same behavior with other inputs in completion_case_failure_payload.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_case_failure_payload_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let completion: Subscribers.Completion<Failed> = .failure(Failed(code: 31))
    switch completion {
    case .finished: r.record("case", "finished")
    case .failure(let error): r.record("case", "failure \(error.code)")
    }
}
