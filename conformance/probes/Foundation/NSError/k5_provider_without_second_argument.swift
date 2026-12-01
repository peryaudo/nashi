// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_k5_provider_without_second_argument(_ r: Recorder) {
    NSError.setUserInfoValueProvider(forDomain: "probe.NSError.k5_provider_without_second_argument") { _, key in
        key == NSLocalizedDescriptionKey ? "K5-PROVIDER" : nil
    }
    let e = NSError(domain: "probe.NSError.k5_provider_without_second_argument", code: 1)
    r.record("before_provider_is_nil", NSError.userInfoValueProvider(forDomain: "probe.NSError.k5_provider_without_second_argument") == nil)
    r.record("before_description", e.localizedDescription)
    NSError.setUserInfoValueProvider(forDomain: "probe.NSError.k5_provider_without_second_argument")
    r.record("after_provider_is_nil", NSError.userInfoValueProvider(forDomain: "probe.NSError.k5_provider_without_second_argument") == nil)
    r.record("after_description_is_provider", e.localizedDescription == "K5-PROVIDER")
    NSError.setUserInfoValueProvider(forDomain: "probe.NSError.k5_provider_without_second_argument", provider: nil)
}
