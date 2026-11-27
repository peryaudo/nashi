// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a record publisher and its recording have the same encoded form.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Sequence_record_decodes_what_recording_encodes(_ r: Recorder) {
    struct Failed: Error, Codable, Equatable {
        var code: Int
    }
    func json<T: Encodable>(_ value: T) -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode([value])).map { String(decoding: $0, as: UTF8.self) }
    }
    let recording = Record<Int, Failed>.Recording(output: [5, 6], completion: .failure(Failed(code: 2)))
    let decoded = (try? JSONEncoder().encode([recording])).flatMap { try? JSONDecoder().decode([Record<Int, Failed>].self, from: $0) }
    r.record("decoded", decoded != nil)
    r.record("output", decoded?.first.map { $0.recording.output })
    r.record("completion equal", decoded?.first.map { $0.recording.completion == recording.completion })
}
