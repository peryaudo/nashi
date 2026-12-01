// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r7_answers_not_in_userInfo_Attempter: Sendable {}

func probe_Foundation_NSError_r7_answers_not_in_userInfo(_ r: Recorder) {
    let d = "probe.NSError.r7_answers_not_in_userInfo"
    let attempter = PE_r7_answers_not_in_userInfo_Attempter()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        switch key {
        case NSLocalizedDescriptionKey: return "R7-DESC"
        case NSLocalizedFailureReasonErrorKey: return "R7-REASON"
        case NSLocalizedRecoverySuggestionErrorKey: return "R7-SUGGEST"
        case NSLocalizedRecoveryOptionsErrorKey: return ["R7-A", "R7-B"]
        case NSRecoveryAttempterErrorKey: return attempter
        case NSHelpAnchorErrorKey: return "R7-HELP"
        default: return nil
        }
    }
    let e = NSError(domain: d, code: 3)
    r.record("before", e.userInfo.keys.sorted())
    _ = e.localizedDescription
    _ = e.localizedFailureReason
    _ = e.localizedRecoverySuggestion
    _ = e.localizedRecoveryOptions
    _ = e.recoveryAttempter
    _ = e.helpAnchor
    r.record("after", e.userInfo.keys.sorted())
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
