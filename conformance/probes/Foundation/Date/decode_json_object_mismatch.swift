// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_object_mismatch(_ r: Recorder) {
    func decode(_ json: String) -> String {
        do {
            let dates = try JSONDecoder().decode([Date].self, from: Data(json.utf8))
            return dates.map { String($0.timeIntervalSinceReferenceDate) }.joined(separator: " ")
        } catch DecodingError.typeMismatch {
            return "typeMismatch"
        } catch DecodingError.valueNotFound {
            return "valueNotFound"
        } catch DecodingError.keyNotFound {
            return "keyNotFound"
        } catch DecodingError.dataCorrupted {
            return "dataCorrupted"
        } catch {
            return "other error"
        }
    }
    r.record("empty", decode("[{}]"))
    r.record("keyed", decode(#"[{"timeIntervalSince1970":0}]"#))
}
