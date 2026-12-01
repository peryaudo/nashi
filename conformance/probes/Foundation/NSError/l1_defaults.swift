// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l1_defaults_E: LocalizedError {
    case a
}

func probe_Foundation_NSError_l1_defaults(_ r: Recorder) {
    let v = PE_l1_defaults_E.a
    r.record("errorDescription_is_nil", v.errorDescription == nil)
    r.record("failureReason_is_nil", v.failureReason == nil)
    r.record("recoverySuggestion_is_nil", v.recoverySuggestion == nil)
    r.record("helpAnchor_is_nil", v.helpAnchor == nil)
}
