// SPDX-License-Identifier: Apache-2.0
// C3: every code point U+0001 to U+007F in the fragment; nil where the result is nil.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c3_fragment_encoding_false_domain(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    var values: [String?] = []
    for v in UInt32(1)...UInt32(127) {
        let text = "http://example.com/#a" + scalar(v) + "b"
        values.append(absText(NSURL(string: text, encodingInvalidCharacters: false)))
    }
    r.record("absoluteStrings", values)
}
