// SPDX-License-Identifier: Apache-2.0
// F7: init(fileURLWithPath:), which may look at the file system.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f7_init_absent_slash_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(fileURLWithPath: "/nashi-probe-absent/probe/y/")
    r.record("absoluteString", absText(n))
    r.record("hasDirectoryPath", n.hasDirectoryPath)
}
