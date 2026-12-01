// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r10_error_created_before(_ r: Recorder) {
    let d = "probe.NSError.r10_error_created_before"
    let e = NSError(domain: d, code: 10)
    let before = e.localizedDescription
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        key == NSLocalizedDescriptionKey ? "R10-PROVIDER" : nil
    }
    let after = e.localizedDescription
    r.record("before_is_provider", before == "R10-PROVIDER")
    r.record("after_is_provider", after == "R10-PROVIDER")
    r.record("after_equals_before", after == before)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
