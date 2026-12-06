// SPDX-License-Identifier: Apache-2.0
// Decoding a demand from a negative integer.
// The public set observes the same behavior with other inputs in demand_decode_json_negative_five.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_decode_json_negative_five_other(_ r: Recorder) {
    let json = Data("[-12]".utf8)
    do {
        let decoded = try JSONDecoder().decode([Subscribers.Demand].self, from: json)
        r.record("threw", false)
        r.record("max", decoded.map { $0.max })
        r.record("isUnlimited", decoded.map { $0 == Subscribers.Demand.unlimited })
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try? encoder.encode(decoded)
        r.record("json", data.map { String(decoding: $0, as: UTF8.self) })
    } catch {
        r.record("threw", true)
        r.record("isDecodingError", error is DecodingError)
        var kind = "notDecodingError"
        if let decodingError = error as? DecodingError {
            switch decodingError {
            case .typeMismatch: kind = "typeMismatch"
            case .valueNotFound: kind = "valueNotFound"
            case .keyNotFound: kind = "keyNotFound"
            case .dataCorrupted: kind = "dataCorrupted"
            @unknown default: kind = "other"
            }
        }
        r.record("decodingErrorCase", kind)
    }
}
