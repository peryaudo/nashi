// SPDX-License-Identifier: Apache-2.0
// B5: a dynamic cast between URL and NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b5_any_to_nsurl_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let u = URL(string: "https://example.org/p?q") else {
        r.record("unwrapped_u", false)
        return
    }
    let any: Any = u
    let n = any as? NSURL
    r.record("isNil", n == nil)
    r.record("absoluteString", absText(n))
}
