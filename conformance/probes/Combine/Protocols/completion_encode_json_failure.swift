// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the encoded form of a failure.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_completion_encode_json_failure(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let values: [Subscribers.Completion<Failed>] = [.failure(Failed(code: 7))]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(values)
    r.record("json", data.map { String(decoding: $0, as: UTF8.self) })
}
