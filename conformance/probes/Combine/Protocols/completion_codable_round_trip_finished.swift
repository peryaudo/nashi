// SPDX-License-Identifier: Apache-2.0
// A finished completion survives encoding and decoding.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_completion_codable_round_trip_finished(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let values: [Subscribers.Completion<Failed>] = [.finished]
    let decoded = (try? JSONEncoder().encode(values)).flatMap { try? JSONDecoder().decode([Subscribers.Completion<Failed>].self, from: $0) }
    r.record("decodedCount", decoded?.count)
    r.record("equal", decoded == values)
}
