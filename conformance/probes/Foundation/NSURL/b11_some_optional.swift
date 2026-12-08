// SPDX-License-Identifier: Apache-2.0
// B11: a URL? holding a value bridged to NSURL?.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b11_some_optional(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let u: URL? = URL(string: "http://example.com/a")
    let n = u as NSURL?
    r.record("isNil", n == nil)
    r.record("absoluteString", absText(n))
}
