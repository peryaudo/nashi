// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l3_other_three_other_Declared: LocalizedError {
    case a
    var failureReason: String? { "why" }
    var recoverySuggestion: String? { "how" }
    var helpAnchor: String? { "anchor" }
}

enum PE_l3_other_three_other_None: LocalizedError {
    case a
}

func probe_Foundation_NSError_l3_other_three_other(_ r: Recorder) {
    let n = PE_l3_other_three_other_Declared.a as NSError
    r.record("localizedFailureReason", n.localizedFailureReason.map { [$0] } ?? [])
    r.record("localizedRecoverySuggestion", n.localizedRecoverySuggestion.map { [$0] } ?? [])
    r.record("helpAnchor", n.helpAnchor.map { [$0] } ?? [])
    let m = PE_l3_other_three_other_None.a as NSError
    r.record("none_failureReason_is_nil", m.localizedFailureReason == nil)
    r.record("none_suggestion_is_nil", m.localizedRecoverySuggestion == nil)
    r.record("none_helpAnchor_is_nil", m.helpAnchor == nil)
}
