// SPDX-License-Identifier: Apache-2.0
// A recording survives encoding and decoding with its elements and its completion.
// The public set observes the same behavior with other inputs in record_recording_codable_round_trip.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Sequence_record_recording_codable_round_trip_other(_ r: Recorder) {
    struct Failed: Error, Codable, Equatable {
        var code: Int
    }
    func json<T: Encodable>(_ value: T) -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode([value])).map { String(decoding: $0, as: UTF8.self) }
    }
    let original = Record<String, Failed>.Recording(output: ["a", "b"], completion: .failure(Failed(code: 7)))
    let decoded = (try? JSONEncoder().encode([original])).flatMap { try? JSONDecoder().decode([Record<String, Failed>.Recording].self, from: $0) }
    r.record("decoded count", decoded?.count)
    r.record("output", decoded?.first.map { $0.output })
    r.record("completion equal", decoded?.first.map { $0.completion == original.completion })
}
