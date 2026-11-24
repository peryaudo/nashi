// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty Data through Data's own encode(to:) and init(from:).
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_round_trip_empty(_ r: Recorder) {
    let e = JSONEncoder()
    e.dataEncodingStrategy = .deferredToData
    let d = JSONDecoder()
    d.dataDecodingStrategy = .deferredToData
    let back = (try? e.encode([Data()])).flatMap { try? d.decode([Data].self, from: $0) }
    r.record("counts", back.map { $0.map { $0.count } })
}
