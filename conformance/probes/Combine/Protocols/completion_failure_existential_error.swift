// SPDX-License-Identifier: Apache-2.0
// A completion whose failure type is any Error carries the error value.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_failure_existential_error(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let completion: Subscribers.Completion<any Error> = .failure(Failed(code: 12))
    if case .failure(let error) = completion {
        r.record("code", (error as? Failed)?.code)
    } else {
        r.record("code", "finished")
    }
}
