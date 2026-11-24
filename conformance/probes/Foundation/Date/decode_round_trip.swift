// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_round_trip(_ r: Recorder) {
    let original = [0.1, -978307200.5, 613917296.123456].map { Date(timeIntervalSinceReferenceDate: $0) }
    let data = try? JSONEncoder().encode(original)
    let decoded = data.flatMap { try? JSONDecoder().decode([Date].self, from: $0) }
    r.record("decodedCount", decoded?.count)
    r.record("equal", decoded == original)
}
