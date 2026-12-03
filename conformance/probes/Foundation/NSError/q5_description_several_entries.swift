// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_several_entries(_ r: Recorder) {
    let d = "probe.NSError.q5_description_several_entries"
    let e = NSError(domain: d, code: 7, userInfo: ["a": 1, "b": "two words"])
    let text = e.description
    let prefix = "Error Domain=\(d) Code=7 \"(null)\" UserInfo={"
    let orderings = [prefix + "a=1, b=two words}", prefix + "b=two words, a=1}"]
    r.record("contains_a_1", text.contains("a=1"))
    r.record("contains_two_words", text.contains("two words"))
    r.record("contains_quoted_two_words", text.contains("\"two words\""))
    r.record("equals_debugDescription", text == e.debugDescription)
    r.record("starts_with_prefix", text.hasPrefix(prefix))
    r.record("ends_with_brace", text.hasSuffix("}"))
    r.record("contains_b_two_words", text.contains("b=two words"))
    r.record("contains_separator", text.contains(", "))
    r.record("character_count", text.count)
    r.record("equals_either_ordering", orderings.contains(text))
}
