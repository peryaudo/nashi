// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q2_description_facts(_ r: Recorder) {
    let d = "probe.NSError.q2_description_facts"
    let errors = [
        NSError(domain: d, code: 7),
        NSError(domain: d, code: 7, userInfo: ["k": "v"]),
        NSError(domain: d, code: 7, userInfo: [NSLocalizedDescriptionKey: "DESC"]),
    ]
    for (i, e) in errors.enumerated() {
        let texts = [e.description, e.debugDescription, String(describing: e), String(reflecting: e)]
        r.record("\(i)_contains_domain", texts.map { $0.contains(d) })
        r.record("\(i)_contains_code", texts.map { $0.contains("7") })
        r.record("\(i)_contains_k", texts.map { $0.contains("k") })
        r.record("\(i)_contains_v", texts.map { $0.contains("v") })
        r.record("\(i)_contains_DESC", texts.map { $0.contains("DESC") })
        r.record("\(i)_description_equals_debugDescription", e.description == e.debugDescription)
        r.record("\(i)_describing_equals_description", String(describing: e) == e.description)
        r.record("\(i)_reflecting_equals_debugDescription", String(reflecting: e) == e.debugDescription)
    }
}
