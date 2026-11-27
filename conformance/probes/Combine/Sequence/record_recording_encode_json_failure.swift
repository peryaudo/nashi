// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the encoded form of a recording that fails.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Sequence_record_recording_encode_json_failure(_ r: Recorder) {
    struct Failed: Error, Codable, Equatable {
        var code: Int
    }
    func json<T: Encodable>(_ value: T) -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode([value])).map { String(decoding: $0, as: UTF8.self) }
    }
    r.record("json", json(Record<Int, Failed>.Recording(output: [1], completion: .failure(Failed(code: 3)))))
}
