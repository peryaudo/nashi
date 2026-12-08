// SPDX-License-Identifier: Apache-2.0
// P11: reference resolution from NSURL and from URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p11_above_root(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let base = URL(string: "http://a/b/c/d;p?q") else {
        r.record("unwrapped_base", false)
        return
    }
    let n = NSURL(string: "../../../g", relativeTo: base)
    let u = URL(string: "../../../g", relativeTo: base)
    r.record("nsurl_isNil", n == nil)
    r.record("nsurl_absoluteString", absText(n))
    r.record("url_isNil", u == nil)
    r.record("url_absoluteString", u?.absoluteString)
}
