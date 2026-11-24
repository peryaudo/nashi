// SPDX-License-Identifier: Apache-2.0
// The error when Data's own init(from:) meets a negative number.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_decode_negative_number(_ r: Recorder) {
    let d = JSONDecoder()
    d.dataDecodingStrategy = .deferredToData
    var kind = "none"
    do {
        _ = try d.decode([Data].self, from: Data("[[-1]]".utf8))
    } catch let error as DecodingError {
        switch error {
        case .typeMismatch: kind = "typeMismatch"
        case .valueNotFound: kind = "valueNotFound"
        case .keyNotFound: kind = "keyNotFound"
        case .dataCorrupted: kind = "dataCorrupted"
        @unknown default: kind = "unknown"
        }
    } catch {
        kind = "other"
    }
    r.record("error", kind)
}
