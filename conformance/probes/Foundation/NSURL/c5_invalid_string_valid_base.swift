// SPDX-License-Identifier: Apache-2.0
// C5: an invalid string with a valid base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c5_invalid_string_valid_base(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    let n = NSURL(string: "http://[::1/x", relativeTo: base)
    r.record("isNil", n == nil)
    r.record("absoluteString", absText(n))
}
