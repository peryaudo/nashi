// SPDX-License-Identifier: Apache-2.0
// F6: init(fileURLWithPath:isDirectory:relativeTo:) with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f6_init_directory_base_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let base = URL(string: "file:///probe/p/") else {
        r.record("unwrapped_base", false)
        return
    }
    let n = NSURL(fileURLWithPath: "q/r", isDirectory: false, relativeTo: base)
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absText(n))
    r.record("baseURL_isNil", n.baseURL == nil)
    r.record("base_absoluteString", n.baseURL?.absoluteString)
}
