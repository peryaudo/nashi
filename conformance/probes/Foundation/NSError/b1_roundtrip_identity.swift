// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_b1_roundtrip_identity(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.b1_roundtrip_identity", code: 1, userInfo: nil)
    let asError: any Error = e
    let back = asError as NSError
    r.record("identical", back === e)
    r.record("domain_matches", back.domain == "probe.NSError.b1_roundtrip_identity")
    r.record("code", back.code)
    r.record("keys", back.userInfo.keys.sorted())
}
