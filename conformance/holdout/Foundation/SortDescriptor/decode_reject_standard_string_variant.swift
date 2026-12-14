// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func decode<T: Decodable>(_ type: T.Type, _ json: String) -> String {
    do {
        _ = try JSONDecoder().decode(type, from: Data(json.utf8))
        return "accepted"
    } catch DecodingError.dataCorrupted {
        return "dataCorrupted"
    } catch DecodingError.typeMismatch {
        return "typeMismatch"
    } catch DecodingError.keyNotFound {
        return "keyNotFound"
    } catch DecodingError.valueNotFound {
        return "valueNotFound"
    } catch {
        return "other error"
    }
}

func probe_Foundation_SortDescriptor_decode_reject_standard_string_variant(_ r: Recorder) {
    r.record("decode", decode(String.StandardComparator.self, #"{"options":1,"isLocalized":false,"order":false}"#))
}
