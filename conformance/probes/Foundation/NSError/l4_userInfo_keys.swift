// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l4_userInfo_keys_E: LocalizedError {
    case a
    var errorDescription: String? { "E-DESC" }
    var failureReason: String? { "E-REASON" }
    var recoverySuggestion: String? { "E-SUGGEST" }
    var helpAnchor: String? { "E-HELP" }
}

func probe_Foundation_NSError_l4_userInfo_keys(_ r: Recorder) {
    let n = PE_l4_userInfo_keys_E.a as NSError
    r.record("before", n.userInfo.keys.sorted())
    _ = n.localizedDescription
    _ = n.localizedFailureReason
    _ = n.localizedRecoverySuggestion
    _ = n.helpAnchor
    _ = n.localizedRecoveryOptions
    _ = n.recoveryAttempter
    r.record("after", n.userInfo.keys.sorted())
}
