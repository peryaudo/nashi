// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r12_wrong_type_description_int(_ r: Recorder) {
    let d = "probe.NSError.r12_wrong_type_description_int"
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        key == NSLocalizedDescriptionKey ? 5 : nil
    }
    let e = NSError(domain: d, code: 12)
    r.record("domain_matches", e.domain == d)
    r.record("provider_set", NSError.userInfoValueProvider(forDomain: d) != nil)
    let value = e.localizedDescription
    r.record("description", value)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
