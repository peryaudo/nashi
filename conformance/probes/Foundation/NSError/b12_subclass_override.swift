// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_b12_subclass_override_Sub: NSError, @unchecked Sendable {
    override var localizedDescription: String { "OVERRIDDEN" }
}

func probe_Foundation_NSError_b12_subclass_override(_ r: Recorder) {
    let s = PE_b12_subclass_override_Sub(domain: "probe.NSError.b12_subclass_override", code: 12, userInfo: nil)
    let asError: any Error = s
    r.record("error_description", asError.localizedDescription)
    r.record("identical", (asError as NSError) === s)
    r.record("domain_matches", s.domain == "probe.NSError.b12_subclass_override")
    r.record("code", s.code)
}
