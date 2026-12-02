// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_facts(_ r: Recorder) {
    let d = "probe.NSError.q5_description_facts"
    let debug = "DEBUGTEXT"
    let desc = "DESC"
    let reason = "REASON."
    let desc4 = "DESC4"
    let errors = [
        NSError(domain: d, code: 7, userInfo: [NSDebugDescriptionErrorKey: debug]),
        NSError(domain: d, code: 7, userInfo: [NSDebugDescriptionErrorKey: debug, NSLocalizedDescriptionKey: desc]),
        NSError(domain: d, code: 7, userInfo: [NSLocalizedFailureReasonErrorKey: reason]),
        NSError(domain: d, code: 7, userInfo: ["NSDescription": desc4]),
    ]
    let candidates = [("debug", debug), ("desc", desc), ("reason", reason), ("desc4", desc4), ("null", "(null)")]
    for (i, e) in errors.enumerated() {
        let text = e.description
        r.record("\(i)_equals_debugDescription", text == e.debugDescription)
        r.record("\(i)_contains", candidates.filter { text.contains($0.1) }.map { $0.0 })
        let parts = text.split(separator: "\"", omittingEmptySubsequences: false)
        let quoted = parts.count >= 3 ? String(parts[1]) : nil
        r.record("\(i)_has_quoted", quoted != nil)
        r.record("\(i)_quoted_source", candidates.filter { $0.1 == quoted }.map { $0.0 })
    }
}
