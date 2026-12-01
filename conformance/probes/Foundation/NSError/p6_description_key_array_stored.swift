// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p6_description_key_array_stored(_ r: Recorder) {
    let d = "probe.NSError.p6_description_key_array_stored"
    let e = NSError(domain: d, code: 6, userInfo: [NSLocalizedDescriptionKey: ["a", "b"]])
    r.record("domain_matches", e.domain == d)
    r.record("code", e.code)
    r.record("userInfo_count", e.userInfo.count)
    r.record("stored", (e.userInfo[NSLocalizedDescriptionKey] as? [String]).map { [$0] } ?? [])
    r.record("stored_is_string", e.userInfo[NSLocalizedDescriptionKey] is String)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
}
