// SPDX-License-Identifier: Apache-2.0
// Malformed JSON: exact diagnostic and index.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_diagnostic_high_surrogate_non_low_escape(_ r: Recorder) {
    do {
        _ = try JSONSerialization.jsonObject(with: Data("[\"\\ud800\\u0061\"]".utf8))
        r.record("threw", false)
    } catch {
        let error = error as NSError
        r.record("threw", true)
        r.record("domain", error.domain)
        r.record("code", error.code)
        r.record("description", error.userInfo["NSDebugDescription"] as? String)
        let index = error.userInfo["NSJSONSerializationErrorIndex"] as? NSNumber
        r.record("index", index?.intValue)
    }
}
