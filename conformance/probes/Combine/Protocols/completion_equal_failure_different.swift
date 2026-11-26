// SPDX-License-Identifier: Apache-2.0
// Two failures with different errors are not equal.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_equal_failure_different(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let a: Subscribers.Completion<Failed> = .failure(Failed(code: 1))
    let b: Subscribers.Completion<Failed> = .failure(Failed(code: 2))
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
