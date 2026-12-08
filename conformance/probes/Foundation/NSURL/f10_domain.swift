// SPDX-License-Identifier: Apache-2.0
// F8: every code point U+0001 to U+007F inside a component of fileURL(withPathComponents:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f10_domain(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    var values: [String?] = []
    for v in UInt32(1)...UInt32(127) {
        let u = NSURL.fileURL(withPathComponents: ["/", "nashi", "a" + scalar(v) + "b"])
        let s: String? = u?.absoluteString
        values.append(s)
    }
    r.record("absoluteStrings", values)
}
