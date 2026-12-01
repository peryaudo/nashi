// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p6_description_key_array(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p6_description_key_array", code: 6, userInfo: [NSLocalizedDescriptionKey: ["a", "b"]])
    r.record("domain_matches", e.domain == "probe.NSError.p6_description_key_array")
    r.record("code", e.code)
    let text = e.localizedDescription
    r.record("description", text)
    r.record("equals_default", text == NSError(domain: "probe.NSError.p6_description_key_array", code: 6).localizedDescription)
}
