// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p8_failure_reason_without_key_other(_ r: Recorder) {
    let suggested = NSError(domain: "probe.NSError.p8_failure_reason_without_key_other", code: -8, userInfo: [NSLocalizedRecoverySuggestionErrorKey: "P8-SUGGEST"])
    let own = NSError(domain: "probe.NSError.p8_failure_reason_without_key_other", code: -8, userInfo: ["own.key": 1])
    r.record("suggested_is_nil", suggested.localizedFailureReason == nil)
    r.record("suggested", suggested.localizedFailureReason ?? "")
    r.record("own_is_nil", own.localizedFailureReason == nil)
    r.record("own", own.localizedFailureReason ?? "")
}
