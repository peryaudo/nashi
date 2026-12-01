// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r1_provider_get(_ r: Recorder) {
    let d = "probe.NSError.r1_provider_get"
    r.record("unused_is_nil", NSError.userInfoValueProvider(forDomain: d) == nil)
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        key == NSLocalizedDescriptionKey ? "R1-PROVIDER" : nil
    }
    let provider = NSError.userInfoValueProvider(forDomain: d)
    r.record("set_is_nil", provider == nil)
    let e = NSError(domain: d, code: 1)
    r.record("called_value", provider?(e, NSLocalizedDescriptionKey) as? String ?? "<not a String>")
    r.record("called_other_is_nil", provider?(e, NSHelpAnchorErrorKey) == nil)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
