// SPDX-License-Identifier: Apache-2.0
// X2: init(scheme:host:path:) with the path "/a", the nearest absolute path. Bounds the ended cases x2_empty_path and x2_path_no_slash.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_path_slash_a(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(scheme: "http", host: "example.com", path: "/a")
    r.record("isNil", n == nil)
    r.record("absoluteString", absText(n))
}
