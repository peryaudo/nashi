// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_b12_subclass_override_other_Sub: NSError, @unchecked Sendable {
    override var localizedDescription: String { "other override" }
}

func probe_Foundation_NSError_b12_subclass_override_other(_ r: Recorder) {
    let s = PE_b12_subclass_override_other_Sub(domain: "probe.NSError.b12_subclass_override_other", code: -12, userInfo: nil)
    let asError: any Error = s
    r.record("error_description", asError.localizedDescription)
    r.record("identical", (asError as NSError) === s)
    r.record("domain_matches", s.domain == "probe.NSError.b12_subclass_override_other")
    r.record("code", s.code)
}
