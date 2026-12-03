// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p16_failure_keys_int_stored_other(_ r: Recorder) {
    let d = "probe.NSError.p16_failure_keys_int_stored_other"
    let reason = NSError(domain: d, code: 16, userInfo: [NSLocalizedFailureReasonErrorKey: 9])
    let failure = NSError(domain: d, code: 16, userInfo: [NSLocalizedFailureErrorKey: 9])
    for (name, e, key) in [("reason", reason, NSLocalizedFailureReasonErrorKey), ("failure", failure, NSLocalizedFailureErrorKey)] {
        r.record(name + "_domain_matches", e.domain == d)
        r.record(name + "_code", e.code)
        r.record(name + "_userInfo_count", e.userInfo.count)
        r.record(name + "_stored", (e.userInfo[key] as? Int).map { [$0] } ?? [])
        r.record(name + "_stored_is_string", e.userInfo[key] is String)
        r.record(name + "_recoverySuggestion_is_nil", e.localizedRecoverySuggestion == nil)
        r.record(name + "_helpAnchor_is_nil", e.helpAnchor == nil)
    }
}
