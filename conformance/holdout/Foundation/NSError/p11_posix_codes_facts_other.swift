// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_posix_codes_facts_other(_ r: Recorder) {
    let codes: [Int] = [
        109, 110, 111, 112, 113, 114, 115, 116, -2, 1000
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
    }
}
