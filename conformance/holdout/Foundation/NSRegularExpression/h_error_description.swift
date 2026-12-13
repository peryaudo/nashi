// SPDX-License-Identifier: Apache-2.0
// E5: the description and failure reason of another malformed pattern.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_description(_ r: Recorder) {
    do {
        _ = try NSRegularExpression(pattern: #"q{3,1}"#)
        r.record("threw", false)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("description", e.description)
        r.record("failureReason_is_nil", e.localizedFailureReason == nil)
        r.record("failureReason", e.localizedFailureReason ?? "")
    }
}
