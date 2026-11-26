// SPDX-License-Identifier: Apache-2.0
// Finite, none, and unlimited demands survive encoding and decoding together.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_codable_round_trip_mixed(_ r: Recorder) {
    let values: [Subscribers.Demand] = [.none, .max(2), .unlimited, .max(Int.max)]
    let decoded = (try? JSONEncoder().encode(values)).flatMap { try? JSONDecoder().decode([Subscribers.Demand].self, from: $0) }
    r.record("decoded", decoded.map { $0.map { $0.max } })
    r.record("equal", decoded == values)
}
