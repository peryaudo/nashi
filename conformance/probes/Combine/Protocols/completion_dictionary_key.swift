// SPDX-License-Identifier: Apache-2.0
// Completions as dictionary keys.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_dictionary_key(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    var table: [Subscribers.Completion<Failed>: String] = [:]
    table[.finished] = "done"
    table[.failure(Failed(code: 5))] = "five"
    table[.failure(Failed(code: 5))] = "five again"
    r.record("count", table.count)
    r.record("finished", table[.finished])
    r.record("five", table[.failure(Failed(code: 5))])
    r.record("six", table[.failure(Failed(code: 6))])
}
