// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r6_provider_nil_answer(_ r: Recorder) {
    let d = "probe.NSError.r6_provider_nil_answer"
    let other = d + ".without_provider"
    NSError.setUserInfoValueProvider(forDomain: d) { _, _ in nil }
    let e = NSError(domain: d, code: 6)
    let plain = NSError(domain: other, code: 6)
    let expected = plain.localizedDescription.replacingOccurrences(of: other, with: d)
    r.record("description_is_default", e.localizedDescription == expected)
    r.record("plain_contains_domain", plain.localizedDescription.contains(other))
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
    r.record("suggestion_is_nil", e.localizedRecoverySuggestion == nil)
    r.record("options_is_nil", e.localizedRecoveryOptions == nil)
    r.record("attempter_is_nil", e.recoveryAttempter == nil)
    r.record("helpAnchor_is_nil", e.helpAnchor == nil)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
