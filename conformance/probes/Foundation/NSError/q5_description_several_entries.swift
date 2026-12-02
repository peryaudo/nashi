// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_several_entries(_ r: Recorder) {
    let d = "probe.NSError.q5_description_several_entries"
    let e = NSError(domain: d, code: 7, userInfo: ["a": 1, "b": "two words"])
    let text = e.description
    r.record("contains_a_1", text.contains("a=1"))
    r.record("contains_two_words", text.contains("two words"))
    r.record("contains_quoted_two_words", text.contains("\"two words\""))
    r.record("equals_debugDescription", text == e.debugDescription)
    r.record("description", text)
}
