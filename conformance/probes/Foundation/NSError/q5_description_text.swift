// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_text(_ r: Recorder) {
    let d = "probe.NSError.q5_description_text"
    let errors = [
        NSError(domain: d, code: 7, userInfo: [NSDebugDescriptionErrorKey: "DEBUGTEXT"]),
        NSError(domain: d, code: 7, userInfo: [NSDebugDescriptionErrorKey: "DEBUGTEXT", NSLocalizedDescriptionKey: "DESC"]),
        NSError(domain: d, code: 7, userInfo: [NSLocalizedFailureReasonErrorKey: "REASON."]),
        NSError(domain: d, code: 7, userInfo: ["NSDescription": "DESC4"]),
    ]
    r.record("descriptions", errors.map { $0.description })
}
