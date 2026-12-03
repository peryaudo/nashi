// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p16_reason_int_description(_ r: Recorder) {
    let d = "probe.NSError.p16_reason_int_description"
    let e = NSError(domain: d, code: 16, userInfo: [NSLocalizedFailureReasonErrorKey: 5])
    r.record("domain_matches", e.domain == d)
    r.record("code", e.code)
    let plain = NSError(domain: d, code: 16).localizedDescription
    let text = e.localizedDescription
    r.record("localizedDescription", text)
    r.record("equals_default", text == plain)
    r.record("contains_5", text.contains("5"))
}
