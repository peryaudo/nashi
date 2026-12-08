// SPDX-License-Identifier: Apache-2.0
// F8: a NUL inside the path. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f8_nul_inside(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(fileURLWithPath: "/nashi/a\u{0}b", isDirectory: false)
    r.record("absoluteString", absText(n))
}
