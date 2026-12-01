// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p6_description_key_int(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p6_description_key_int", code: 6, userInfo: [NSLocalizedDescriptionKey: 5])
    r.record("domain_matches", e.domain == "probe.NSError.p6_description_key_int")
    r.record("code", e.code)
    let text = e.localizedDescription
    r.record("description", text)
    r.record("equals_default", text == NSError(domain: "probe.NSError.p6_description_key_int", code: 6).localizedDescription)
}
