// SPDX-License-Identifier: Apache-2.0
// A finite demand survives encoding and decoding.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_codable_round_trip_max(_ r: Recorder) {
    let values: [Subscribers.Demand] = [.max(5)]
    let decoded = (try? JSONEncoder().encode(values)).flatMap { try? JSONDecoder().decode([Subscribers.Demand].self, from: $0) }
    r.record("decoded", decoded.map { $0.map { $0.max } })
    r.record("equal", decoded == values)
}
