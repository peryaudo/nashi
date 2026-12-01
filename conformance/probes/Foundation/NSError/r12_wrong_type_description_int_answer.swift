// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r12_wrong_type_description_int_answer(_ r: Recorder) {
    let d = "probe.NSError.r12_wrong_type_description_int_answer"
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        key == NSLocalizedDescriptionKey ? 5 : nil
    }
    let e = NSError(domain: d, code: 12)
    r.record("domain_matches", e.domain == d)
    r.record("userInfo_count", e.userInfo.count)
    let provider = NSError.userInfoValueProvider(forDomain: d)
    r.record("provider_set", provider != nil)
    let answer = provider?(e, NSLocalizedDescriptionKey)
    r.record("answer", (answer as? Int).map { [$0] } ?? [])
    r.record("answer_is_string", answer is String)
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
