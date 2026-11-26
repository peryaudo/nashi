// SPDX-License-Identifier: Apache-2.0
// Matching the finished case.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_case_finished(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let completion: Subscribers.Completion<Failed> = .finished
    switch completion {
    case .finished: r.record("case", "finished")
    case .failure(let error): r.record("case", "failure \(error.code)")
    }
}
