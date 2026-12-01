// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r3_provider_answers_Attempter: Sendable {}

func probe_Foundation_NSError_r3_provider_answers(_ r: Recorder) {
    let d = "probe.NSError.r3_provider_answers"
    let attempter = PE_r3_provider_answers_Attempter()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        switch key {
        case NSLocalizedDescriptionKey: return "R3-DESC"
        case NSLocalizedFailureReasonErrorKey: return "R3-REASON"
        case NSLocalizedRecoverySuggestionErrorKey: return "R3-SUGGEST"
        case NSLocalizedRecoveryOptionsErrorKey: return ["R3-A", "R3-B"]
        case NSRecoveryAttempterErrorKey: return attempter
        case NSHelpAnchorErrorKey: return "R3-HELP"
        default: return nil
        }
    }
    let e = NSError(domain: d, code: 3)
    r.record("localizedDescription", e.localizedDescription)
    r.record("localizedFailureReason", e.localizedFailureReason.map { [$0] } ?? [])
    r.record("localizedRecoverySuggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    r.record("localizedRecoveryOptions", e.localizedRecoveryOptions.map { [$0] } ?? [])
    r.record("recoveryAttempter_identical", e.recoveryAttempter.map { $0 as AnyObject } === attempter)
    r.record("helpAnchor", e.helpAnchor.map { [$0] } ?? [])
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
