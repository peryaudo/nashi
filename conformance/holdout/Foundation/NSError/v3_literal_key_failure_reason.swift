// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_v3_literal_key_failure_reason(_ r: Recorder) {
    let literal = String(String(NSLocalizedFailureReasonErrorKey).unicodeScalars.map { Character($0) })
    let e = NSError(domain: "probe.NSError.v3_literal_key_failure_reason", code: 4, userInfo: [literal: "V3-VALUE"])
    r.record("literal_equals_constant", literal == NSLocalizedFailureReasonErrorKey)
    r.record("localizedFailureReason_is_value", e.localizedFailureReason == "V3-VALUE")
}
