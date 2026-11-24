// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_MatchingPolicy_decode_string_strict(_ r: Recorder) {
    let json = #"["strict"]"#
    var outcome = "decoded"
    do {
        _ = try JSONDecoder().decode([Calendar.MatchingPolicy].self, from: Data(json.utf8))
    } catch DecodingError.keyNotFound(let key, _) {
        outcome = "keyNotFound " + key.stringValue
    } catch DecodingError.typeMismatch {
        outcome = "typeMismatch"
    } catch DecodingError.valueNotFound {
        outcome = "valueNotFound"
    } catch DecodingError.dataCorrupted {
        outcome = "dataCorrupted"
    } catch {
        outcome = "other error"
    }
    r.record("outcome", outcome)
}
