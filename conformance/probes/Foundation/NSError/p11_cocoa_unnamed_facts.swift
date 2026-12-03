// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_unnamed_facts(_ r: Recorder) {
    let codes: [Int] = [
        0, 1, 3, 5, 254, 265, 515, 519, 641, 643, 4098, 4100, 4867, -1
    ]
    let unknown = NSError(domain: NSCocoaErrorDomain, code: 987654321).localizedDescription
    for code in codes {
        let e = NSError(domain: NSCocoaErrorDomain, code: code)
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
