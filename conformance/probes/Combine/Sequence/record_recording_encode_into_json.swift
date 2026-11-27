// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what encode(into:) of a recording writes to the encoder of the value that calls it.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Sequence_record_recording_encode_into_json(_ r: Recorder) {
    struct Failed: Error, Codable, Equatable {
        var code: Int
    }
    func json<T: Encodable>(_ value: T) -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode([value])).map { String(decoding: $0, as: UTF8.self) }
    }
    struct Box: Encodable {
        let recording: Record<Int, Failed>.Recording
        func encode(to encoder: any Encoder) throws {
            try recording.encode(into: encoder)
        }
    }
    r.record("json", json(Box(recording: Record<Int, Failed>.Recording(output: [1, 2], completion: .failure(Failed(code: 3))))))
}
