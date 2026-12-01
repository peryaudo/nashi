// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r4_dictionary_wins_other_Log: @unchecked Sendable {
    var keys: [String] = []
    var errors: [NSError] = []
}

final class PE_r4_dictionary_wins_other_Attempter: Sendable {}

func probe_Foundation_NSError_r4_dictionary_wins_other(_ r: Recorder) {
    let d = "probe.NSError.r4_dictionary_wins_other"
    let log = PE_r4_dictionary_wins_other_Log()
    let stored = PE_r4_dictionary_wins_other_Attempter()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        log.keys.append(key)
        switch key {
        case NSLocalizedRecoveryOptionsErrorKey: return ["FROM-PROVIDER"]
        case NSRecoveryAttempterErrorKey: return PE_r4_dictionary_wins_other_Attempter()
        default: return "FROM-PROVIDER"
        }
    }
    let e = NSError(domain: d, code: 4, userInfo: [
        NSLocalizedDescriptionKey: "STORED-DESC",
        NSLocalizedFailureReasonErrorKey: "STORED-REASON",
        NSLocalizedRecoverySuggestionErrorKey: "STORED-SUGGEST",
        NSLocalizedRecoveryOptionsErrorKey: ["S-1", "S-2"],
        NSRecoveryAttempterErrorKey: stored,
        NSHelpAnchorErrorKey: "STORED-HELP",
    ])
    func count(_ key: String) -> Int { log.keys.filter { $0 == key }.count }
    r.record("localizedDescription", e.localizedDescription)
    r.record("localizedDescription_calls", count(NSLocalizedDescriptionKey))
    r.record("localizedFailureReason", e.localizedFailureReason.map { [$0] } ?? [])
    r.record("localizedFailureReason_calls", count(NSLocalizedFailureReasonErrorKey))
    r.record("localizedRecoverySuggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    r.record("localizedRecoverySuggestion_calls", count(NSLocalizedRecoverySuggestionErrorKey))
    r.record("localizedRecoveryOptions", e.localizedRecoveryOptions.map { [$0] } ?? [])
    r.record("localizedRecoveryOptions_calls", count(NSLocalizedRecoveryOptionsErrorKey))
    r.record("recoveryAttempter_is_stored", e.recoveryAttempter.map { $0 as AnyObject } === stored)
    r.record("recoveryAttempter_calls", count(NSRecoveryAttempterErrorKey))
    r.record("helpAnchor", e.helpAnchor.map { [$0] } ?? [])
    r.record("helpAnchor_calls", count(NSHelpAnchorErrorKey))
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
