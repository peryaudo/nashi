// SPDX-License-Identifier: Apache-2.0
// Two failures with equal errors are equal.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_equal_failure_same(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let a: Subscribers.Completion<Failed> = .failure(Failed(code: 1))
    let b: Subscribers.Completion<Failed> = .failure(Failed(code: 1))
    r.record("equal", a == b)
}
