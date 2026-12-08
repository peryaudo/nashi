// SPDX-License-Identifier: Apache-2.0
// X2: every code point U+0001 to U+007F inside the path of init(scheme:host:path:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_domain_other(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    var values: [String?] = []
    for v in UInt32(1)...UInt32(127) {
        values.append(absText(NSURL(scheme: "http", host: "example.com", path: "/probe/x" + scalar(v) + "y")))
    }
    r.record("absoluteStrings", values)
}
