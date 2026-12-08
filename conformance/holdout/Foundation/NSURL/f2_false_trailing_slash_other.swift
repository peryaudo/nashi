// SPDX-License-Identifier: Apache-2.0
// F2: the isDirectory flag against a trailing slash.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f2_false_trailing_slash_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(fileURLWithPath: "/probe/e/", isDirectory: false)
    r.record("absoluteString", absText(n))
    r.record("hasDirectoryPath", n.hasDirectoryPath)
    r.record("path", n.path)
}
