// SPDX-License-Identifier: Apache-2.0
// F8: every code point U+0001 to U+007F inside a file path.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f8_domain_other(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    var values: [String?] = []
    for v in UInt32(1)...UInt32(127) {
        let n = NSURL(fileURLWithPath: "/probe/x" + scalar(v) + "y", isDirectory: false)
        values.append(absText(n))
    }
    r.record("absoluteStrings", values)
}
