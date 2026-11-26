// SPDX-License-Identifier: Apache-2.0
// A failure survives encoding and decoding with its error.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_completion_codable_round_trip_failure(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let values: [Subscribers.Completion<Failed>] = [.failure(Failed(code: 3))]
    let decoded = (try? JSONEncoder().encode(values)).flatMap { try? JSONDecoder().decode([Subscribers.Completion<Failed>].self, from: $0) }
    r.record("decodedCount", decoded?.count)
    r.record("equal", decoded == values)
}
