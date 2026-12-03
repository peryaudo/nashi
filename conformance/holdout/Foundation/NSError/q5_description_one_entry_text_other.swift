// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_one_entry_text_other(_ r: Recorder) {
    let d = "probe.NSError.q5_description_one_entry_text_other"
    let cases: [(String, [String: Any])] = [
        ("a", [NSDebugDescriptionErrorKey: "OTHERDEBUG"]),
        ("c", [NSLocalizedFailureReasonErrorKey: "WHY-SO."]),
        ("d", ["NSDescription": "OTHERNSDESC"]),
        ("f", ["n": 42]),
        ("g", ["s": "three short words"]),
    ]
    for (label, info) in cases {
        let e = NSError(domain: d, code: 7, userInfo: info)
        r.record("\(label)_description", e.description)
        r.record("\(label)_equals_debugDescription", e.description == e.debugDescription)
    }
}
