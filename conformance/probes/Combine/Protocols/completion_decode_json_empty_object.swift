// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what decoding a completion from an empty JSON object does.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_completion_decode_json_empty_object(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let json = Data("[{}]".utf8)
    do {
        let decoded = try JSONDecoder().decode([Subscribers.Completion<Failed>].self, from: json)
        r.record("threw", false)
        r.record("isFinished", decoded.map { $0 == .finished })
    } catch {
        r.record("threw", true)
        r.record("isDecodingError", error is DecodingError)
    }
}
