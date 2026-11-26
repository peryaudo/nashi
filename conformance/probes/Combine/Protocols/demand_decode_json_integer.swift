// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a bare JSON integer decodes as a demand, and as which.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_decode_json_integer(_ r: Recorder) {
    let json = Data("[5]".utf8)
    do {
        let decoded = try JSONDecoder().decode([Subscribers.Demand].self, from: json)
        r.record("threw", false)
        r.record("decoded", decoded.map { $0.max })
    } catch {
        r.record("threw", true)
        r.record("isDecodingError", error is DecodingError)
    }
}
