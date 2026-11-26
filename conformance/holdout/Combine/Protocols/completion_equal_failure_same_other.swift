// SPDX-License-Identifier: Apache-2.0
// Two failures with equal errors are equal.
// The public set observes the same behavior with other inputs in completion_equal_failure_same.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_equal_failure_same_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let a: Subscribers.Completion<Failed> = .failure(Failed(code: 404))
    let b: Subscribers.Completion<Failed> = .failure(Failed(code: 404))
    r.record("equal", a == b)
}
