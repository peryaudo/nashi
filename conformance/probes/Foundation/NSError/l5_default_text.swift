// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l5_default_text_Plain: Error {
    case a
}

enum PE_l5_default_text_NilDescription: LocalizedError {
    case a
    var errorDescription: String? { nil }
}

func probe_Foundation_NSError_l5_default_text(_ r: Recorder) {
    func withoutModule(_ n: NSError) -> String {
        let suffix = String(n.domain.split(separator: ".").last ?? "")
        return n.localizedDescription.replacingOccurrences(of: n.domain, with: suffix)
    }
    r.record("plain", withoutModule(PE_l5_default_text_Plain.a as NSError))
    r.record("nil_description", withoutModule(PE_l5_default_text_NilDescription.a as NSError))
}
