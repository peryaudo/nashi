// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_single_facts(_ r: Recorder) {
    let codes: [Int] = [
        1000, -100, -400, 1 << 14, 16383, (1 << 26) - 1, 1 << 26, 5 << 26, 1650, 27650,
        (1 << 32) + 5, (1 << 32) + 61
    ]
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    for code in codes {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        let expected = unknown.replacingOccurrences(of: "987654321", with: String(code))
        r.record("\(code)_matches_unknown", e.localizedDescription == expected)
        r.record("\(code)_failureReason_is_nil", e.localizedFailureReason == nil)
        r.record("\(code)_suggestion_is_nil", e.localizedRecoverySuggestion == nil)
        r.record("\(code)_helpAnchor_is_nil", e.helpAnchor == nil)
        r.record("\(code)_recoveryOptions_is_nil", e.localizedRecoveryOptions == nil)
        r.record("\(code)_recoveryAttempter_is_nil", e.recoveryAttempter == nil)
        r.record("\(code)_userInfo_count_after", e.userInfo.count)
    }
    for (code, _) in [((1 << 32) + 5, 5), ((1 << 32) + 61, 61)] {
        let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
        r.record("\(code)_contains_code", d.contains(String(code)))
    }
    for (code, low) in [((1 << 32) + 5, 5), ((1 << 32) + 61, 61)] {
        let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
        let lowDescription = NSError(domain: NSMachErrorDomain, code: low).localizedDescription
        r.record("\(code)_low_word_description_matches",
                 d.replacingOccurrences(of: String(code), with: String(low)) == lowDescription)
    }
}
