// SPDX-License-Identifier: Apache-2.0
// F6: isDirectory true with a directory base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f6_init_directory_flag_with_base(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let base = URL(string: "file:///nashi/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    let n = NSURL(fileURLWithPath: "b/c", isDirectory: true, relativeTo: base)
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absText(n))
}
