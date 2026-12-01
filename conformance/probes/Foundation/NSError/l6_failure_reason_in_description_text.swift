// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l6_failure_reason_in_description_text_E: LocalizedError {
    case a
    var failureReason: String? { "E-REASON" }
}

func probe_Foundation_NSError_l6_failure_reason_in_description_text(_ r: Recorder) {
    let text = (PE_l6_failure_reason_in_description_text_E.a as NSError).localizedDescription
    r.record("description", text)
}
