// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of two NSURL objects.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q2_default_port_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let a = NSURL(string: "https://example.org:443/") else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = NSURL(string: "https://example.org/") else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("isEqual", a.isEqual(b))
    r.record("isEqual_reversed", b.isEqual(a))
    r.record("a_absoluteString", absText(a))
    r.record("b_absoluteString", absText(b))
    r.record("url_equal", (a as URL) == (b as URL))
}
