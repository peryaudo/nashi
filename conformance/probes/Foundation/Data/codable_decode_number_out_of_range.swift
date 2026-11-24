// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the error when a number does not fit a byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_decode_number_out_of_range(_ r: Recorder) {
    let d = JSONDecoder()
    d.dataDecodingStrategy = .deferredToData
    var kind = "none"
    do {
        _ = try d.decode([Data].self, from: Data("[[1,256]]".utf8))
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
