// SPDX-License-Identifier: Apache-2.0
// A finished completion and a failure are not equal.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_equal_finished_and_failure(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let a: Subscribers.Completion<Failed> = .finished
    let b: Subscribers.Completion<Failed> = .failure(Failed(code: 0))
    r.record("equal", a == b)
    r.record("reversed", b == a)
}
