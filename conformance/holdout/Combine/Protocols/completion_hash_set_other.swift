// SPDX-License-Identifier: Apache-2.0
// Equal completions are one member of a set.
// The public set observes the same behavior with other inputs in completion_hash_set.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_hash_set_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let set: Set<Subscribers.Completion<Failed>> = [.failure(Failed(code: 9)), .failure(Failed(code: 8)), .failure(Failed(code: 9)), .failure(Failed(code: 7))]
    r.record("count", set.count)
    r.record("containsFinished", set.contains(.finished))
    r.record("containsThree", set.contains(.failure(Failed(code: 3))))
}
