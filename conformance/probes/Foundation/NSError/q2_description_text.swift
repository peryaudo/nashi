// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q2_description_text(_ r: Recorder) {
    let d = "probe.NSError.q2_description_text"
    let errors = [
        NSError(domain: d, code: 7),
        NSError(domain: d, code: 7, userInfo: ["k": "v"]),
        NSError(domain: d, code: 7, userInfo: [NSLocalizedDescriptionKey: "DESC"]),
    ]
    for (i, e) in errors.enumerated() {
        r.record("\(i)_description", e.description)
        r.record("\(i)_debugDescription", e.debugDescription)
        r.record("\(i)_describing", String(describing: e))
        r.record("\(i)_reflecting", String(reflecting: e))
    }
}
