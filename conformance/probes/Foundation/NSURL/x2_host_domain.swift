// SPDX-License-Identifier: Apache-2.0
// X2: every code point U+0001 to U+007F inside the host a<c>b.example of init(scheme:host:path:).
// The delimiters / ? # @ : [ ] % are each probed alone (x2_host_delimiter_*), as they may end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_host_domain(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let apart: Set<UInt32> = [0x2F, 0x3F, 0x23, 0x40, 0x3A, 0x5B, 0x5D, 0x25]
    var values: [String?] = []
    for v in UInt32(1)...UInt32(127) {
        if apart.contains(v) {
            values.append("apart")
            continue
        }
        values.append(absText(NSURL(scheme: "http", host: "a" + scalar(v) + "b.example", path: "/p")))
    }
    r.record("absoluteStrings", values)
}
