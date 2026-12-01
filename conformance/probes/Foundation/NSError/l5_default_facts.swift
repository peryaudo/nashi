// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l5_default_facts_Plain: Error {
    case a
}

enum PE_l5_default_facts_NilDescription: LocalizedError {
    case a
    var errorDescription: String? { nil }
}

func probe_Foundation_NSError_l5_default_facts(_ r: Recorder) {
    func suffix(_ s: String) -> String { String(s.split(separator: ".").last ?? "") }
    for (name, n) in [("plain", PE_l5_default_facts_Plain.a as NSError), ("nil_description", PE_l5_default_facts_NilDescription.a as NSError)] {
        let text = n.localizedDescription
        let same = NSError(domain: n.domain, code: n.code)
        r.record(name + "_contains_type_name", text.contains(suffix(n.domain)))
        r.record(name + "_contains_code", text.contains(String(n.code)))
        r.record(name + "_equals_plain_nserror", text == same.localizedDescription)
    }
}
