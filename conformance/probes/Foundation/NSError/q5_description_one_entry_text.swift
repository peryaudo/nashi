// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_one_entry_text(_ r: Recorder) {
    let d = "probe.NSError.q5_description_one_entry_text"
    let cases: [(String, [String: Any])] = [
        ("a", [NSDebugDescriptionErrorKey: "DEBUGTEXT"]),
        ("c", [NSLocalizedFailureReasonErrorKey: "REASON."]),
        ("d", ["NSDescription": "DESC4"]),
        ("f", ["a": 1]),
        ("g", ["b": "two words"]),
    ]
    for (label, info) in cases {
        let e = NSError(domain: d, code: 7, userInfo: info)
        r.record("\(label)_description", e.description)
        r.record("\(label)_equals_debugDescription", e.description == e.debugDescription)
    }
}
