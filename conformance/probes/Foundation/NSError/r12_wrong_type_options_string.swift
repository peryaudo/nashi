// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r12_wrong_type_options_string(_ r: Recorder) {
    let d = "probe.NSError.r12_wrong_type_options_string"
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        key == NSLocalizedRecoveryOptionsErrorKey ? "Retry" : nil
    }
    let e = NSError(domain: d, code: 12)
    r.record("domain_matches", e.domain == d)
    r.record("provider_set", NSError.userInfoValueProvider(forDomain: d) != nil)
    let value = e.localizedRecoveryOptions
    r.record("options_is_nil", value == nil)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
