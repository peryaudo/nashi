// SPDX-License-Identifier: Apache-2.0
// E5: the description and failure reason of the error of a malformed pattern.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e5_error_description_open_paren(_ r: Recorder) {
    do {
        _ = try NSRegularExpression(pattern: #"("#)
        r.record("threw", false)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("description", e.description)
        r.record("failureReason_is_nil", e.localizedFailureReason == nil)
        r.record("failureReason", e.localizedFailureReason ?? "")
    }
}
