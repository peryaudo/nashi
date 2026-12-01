// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p9_wrong_type_options_string_stored(_ r: Recorder) {
    let d = "probe.NSError.p9_wrong_type_options_string_stored"
    let e = NSError(domain: d, code: 9, userInfo: [NSLocalizedRecoveryOptionsErrorKey: "Retry"])
    r.record("domain_matches", e.domain == d)
    r.record("code", e.code)
    r.record("userInfo_count", e.userInfo.count)
    r.record("stored", (e.userInfo[NSLocalizedRecoveryOptionsErrorKey] as? String).map { [$0] } ?? [])
    r.record("stored_is_string", e.userInfo[NSLocalizedRecoveryOptionsErrorKey] is String)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
}
