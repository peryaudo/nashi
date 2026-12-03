// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_debug_and_desc_facts(_ r: Recorder) {
    let d = "probe.NSError.q5_description_debug_and_desc_facts"
    let debug = "DEBUGTEXT"
    let desc = "DESC"
    let e = NSError(domain: d, code: 7, userInfo: [NSDebugDescriptionErrorKey: debug, NSLocalizedDescriptionKey: desc])
    let text = e.description
    let candidates = [("debug", debug), ("desc", desc), ("null", "(null)")]
    r.record("equals_debugDescription", text == e.debugDescription)
    r.record("contains", candidates.filter { text.contains($0.1) }.map { $0.0 })
    let parts = text.split(separator: "\"", omittingEmptySubsequences: false)
    let quoted = parts.count >= 3 ? String(parts[1]) : nil
    r.record("has_quoted", quoted != nil)
    r.record("quoted_source", candidates.filter { $0.1 == quoted }.map { $0.0 })
    r.record("character_count", text.count)
}
