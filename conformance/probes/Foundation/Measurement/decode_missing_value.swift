// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_missing_value(_ r: Recorder) {
    let json = #"{"unit":{"symbol":"km","converter":{"coefficient":1000,"constant":0}}}"#

    var outcome = "decoded"
    do {
        _ = try JSONDecoder().decode(Measurement<UnitLength>.self, from: Data(json.utf8))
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
