// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_posix_wide_facts(_ r: Recorder) {
    let codes: [Int] = [
        (1 << 32) + 13, (1 << 32) + 108, 1 << 32, (1 << 31) - 1, 1 << 31, Int.max, Int.min
    ]
    let unknown = NSError(domain: NSPOSIXErrorDomain, code: 987654321).localizedDescription
    for code in codes {
        let e = NSError(domain: NSPOSIXErrorDomain, code: code)
        let expected = unknown.replacingOccurrences(of: "987654321", with: String(code))
        r.record("\(code)_matches_unknown", e.localizedDescription == expected)
        r.record("\(code)_failureReason_is_nil", e.localizedFailureReason == nil)
        r.record("\(code)_suggestion_is_nil", e.localizedRecoverySuggestion == nil)
        r.record("\(code)_helpAnchor_is_nil", e.helpAnchor == nil)
        r.record("\(code)_recoveryOptions_is_nil", e.localizedRecoveryOptions == nil)
        r.record("\(code)_recoveryAttempter_is_nil", e.recoveryAttempter == nil)
        r.record("\(code)_userInfo_count_after", e.userInfo.count)
        r.record("\(code)_contains_code", e.localizedDescription.contains(String(code)))
    }
    for (code, low) in [((1 << 32) + 13, 13)] {
        let reason = NSError(domain: NSPOSIXErrorDomain, code: code).localizedFailureReason
        let lowReason = NSError(domain: NSPOSIXErrorDomain, code: low).localizedFailureReason
        r.record("\(code)_low_word_failureReason_matches", reason == lowReason)
    }
    for (code, low) in [((1 << 32) + 108, 108), (1 << 32, 0)] {
        let d = NSError(domain: NSPOSIXErrorDomain, code: code).localizedDescription
        let lowDescription = NSError(domain: NSPOSIXErrorDomain, code: low).localizedDescription
        r.record("\(code)_low_word_description_matches",
                 d.replacingOccurrences(of: String(code), with: String(low)) == lowDescription)
    }
}
