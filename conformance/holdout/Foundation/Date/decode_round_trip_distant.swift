// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_round_trip_distant(_ r: Recorder) {
    let original = [Date.distantPast, Date.distantFuture, Date(timeIntervalSince1970: 0.3)]
    let data = try? JSONEncoder().encode(original)
    let decoded = data.flatMap { try? JSONDecoder().decode([Date].self, from: $0) }
    r.record("decodedCount", decoded?.count)
    r.record("equal", decoded == original)
    r.record("text", data.flatMap { String(data: $0, encoding: .utf8) })
}
