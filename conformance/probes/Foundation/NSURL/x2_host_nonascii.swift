// SPDX-License-Identifier: Apache-2.0
// X2: init(scheme:host:path:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_host_nonascii(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(scheme: "http", host: "\u{E9}xample.com", path: "/a")
    r.record("isNil", n == nil)
    r.record("absoluteString", absText(n))
}
