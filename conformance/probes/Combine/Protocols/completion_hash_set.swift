// SPDX-License-Identifier: Apache-2.0
// Equal completions are one member of a set.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_hash_set(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let set: Set<Subscribers.Completion<Failed>> = [.finished, .finished, .failure(Failed(code: 1)), .failure(Failed(code: 1)), .failure(Failed(code: 2))]
    r.record("count", set.count)
    r.record("containsFinished", set.contains(.finished))
    r.record("containsThree", set.contains(.failure(Failed(code: 3))))
}
