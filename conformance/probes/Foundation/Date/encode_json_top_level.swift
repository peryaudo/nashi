// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_encode_json_top_level(_ r: Recorder) {
    var outcome = "other error"
    do {
        let data = try JSONEncoder().encode(Date(timeIntervalSinceReferenceDate: 42.5))
        outcome = String(data: data, encoding: .utf8) ?? "not UTF-8"
    } catch EncodingError.invalidValue {
        outcome = "invalidValue"
    } catch {
        outcome = "other error"
    }
    r.record("json", outcome)
}
