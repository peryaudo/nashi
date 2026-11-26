// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what decoding a demand from a JSON string does.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_decode_json_string(_ r: Recorder) {
    let json = Data("[\"unlimited\"]".utf8)
    do {
        let decoded = try JSONDecoder().decode([Subscribers.Demand].self, from: json)
        r.record("threw", false)
        r.record("decoded", decoded.map { $0.max })
    } catch {
        r.record("threw", true)
        r.record("isDecodingError", error is DecodingError)
    }
}
