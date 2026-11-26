// SPDX-License-Identifier: Apache-2.0
// Two finished completions are equal.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_equal_finished(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let a: Subscribers.Completion<Failed> = .finished
    let b: Subscribers.Completion<Failed> = .finished
    r.record("equal", a == b)
}
