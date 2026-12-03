// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b16_description_text_E: Error {
    case p(Int)
    case q
}

struct PE_b16_description_text_S: Error {
    var x: Int
}

func probe_Foundation_NSError_b16_description_text(_ r: Recorder) {
    let module = String(String(reflecting: PE_b16_description_text_E.self).prefix { $0 != "." })
    func strip(_ s: String) -> String {
        s.hasPrefix(module + ".") ? String(s.dropFirst(module.count + 1)) : s
    }
    let values: [(String, any Error)] = [
        ("payload", PE_b16_description_text_E.p(1)),
        ("no_payload", PE_b16_description_text_E.q),
        ("struct", PE_b16_description_text_S(x: 1)),
    ]
    for (name, v) in values {
        let n = v as NSError
        r.record(name + "_description", strip(n.description))
        r.record(name + "_debugDescription", strip(n.debugDescription))
    }
}
