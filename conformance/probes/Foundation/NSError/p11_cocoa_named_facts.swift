// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_named_facts(_ r: Recorder) {
    let codes: [Int] = [
        4, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 512, 513, 514, 516, 517, 518, 640, 642,
        768, 769, 1024, 2048, 3072, 3328, 3584, 3585, 3586, 3587, 3588, 3840, 3841, 3842, 3851,
        3852, 4097, 4099, 4101, 4353, 4354, 4355, 4608, 4609, 4610, 4611, 4864, 4865, 4866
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
