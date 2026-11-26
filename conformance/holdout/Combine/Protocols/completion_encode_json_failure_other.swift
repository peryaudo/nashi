// SPDX-License-Identifier: Apache-2.0
// The encoded form of a failure.
// The public set observes the same behavior with other inputs in completion_encode_json_failure.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_completion_encode_json_failure_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let values: [Subscribers.Completion<Failed>] = [.failure(Failed(code: 250))]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(values)
    r.record("json", data.map { String(decoding: $0, as: UTF8.self) })
}
