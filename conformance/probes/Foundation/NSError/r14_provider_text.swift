// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_r14_provider_text(_ r: Recorder) {
    let base = "probe.NSError.r14_provider_text"
    let cases: [(String, String, String)] = [
        ("debug", NSDebugDescriptionErrorKey, "P-DEBUG"),
        ("nsdescription", "NSDescription", "P-DESC4"),
        ("localized_description", NSLocalizedDescriptionKey, "P-DESC"),
        ("failure_reason", NSLocalizedFailureReasonErrorKey, "P-REASON"),
    ]
    for (name, answered, answer) in cases {
        let d = base + "." + name
        NSError.setUserInfoValueProvider(forDomain: d) { _, key in
            if key == answered { return answer }
            return nil
        }
        let text = NSError(domain: d, code: 14).description
        r.record(name, text.replacingOccurrences(of: d, with: name))
        NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
    }
}
