// SPDX-License-Identifier: Apache-2.0
// A failure survives encoding and decoding with its error.
// The public set observes the same behavior with other inputs in completion_codable_round_trip_failure.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_completion_codable_round_trip_failure_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let values: [Subscribers.Completion<Failed>] = [.failure(Failed(code: 88)), .failure(Failed(code: 89))]
    let decoded = (try? JSONEncoder().encode(values)).flatMap { try? JSONDecoder().decode([Subscribers.Completion<Failed>].self, from: $0) }
    r.record("decodedCount", decoded?.count)
    r.record("equal", decoded == values)
}
