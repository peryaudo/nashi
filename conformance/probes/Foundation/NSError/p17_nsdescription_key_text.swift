// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p17_nsdescription_key_text(_ r: Recorder) {
    let d = "probe.NSError.p17_nsdescription_key_text"
    let only = NSError(domain: d, code: 17, userInfo: ["NSDescription": "DESC4"])
    let withReason = NSError(domain: d, code: 17, userInfo: ["NSDescription": "DESC4", NSLocalizedFailureReasonErrorKey: "REASON."])
    let none = NSError(domain: d, code: 17)
    r.record("only", only.localizedDescription)
    r.record("with_reason", withReason.localizedDescription)
    r.record("none", none.localizedDescription)
}
