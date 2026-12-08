// SPDX-License-Identifier: Apache-2.0
// A4: every code point U+0001 to U+007F as <c> in the extension t<c>xt.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a4_domain(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    guard let n = NSURL(string: "http://example.com/a/b") else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("unwrapped_u", false)
        return
    }
    var fromClass: [String?] = []
    var fromURL: [String] = []
    for v in UInt32(1)...UInt32(127) {
        let ext = "t" + scalar(v) + "xt"
        let x = n.appendingPathExtension(ext)
        let s: String? = x?.absoluteString
        fromClass.append(s)
        fromURL.append(u.appendingPathExtension(ext).absoluteString)
    }
    r.record("nsurl_absoluteStrings", fromClass)
    r.record("url_absoluteStrings", fromURL)
}
