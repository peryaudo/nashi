// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_values(_ r: Recorder) {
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
    r.record("mixed", decode("[0, -1.25, 1e2, 63113904000]"))
    r.record("empty", decode("[]"))
    r.record("null", decode("[1, null]"))
}
