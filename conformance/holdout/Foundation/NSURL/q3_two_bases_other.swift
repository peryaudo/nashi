// SPDX-License-Identifier: Apache-2.0
// Q3: isEqual(_:) of two NSURL objects.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q3_two_bases_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let a = NSURL(string: "z", relativeTo: URL(string: "https://example.org/p/")!) else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = NSURL(string: "z", relativeTo: URL(string: "https://example.net/p/")!) else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("isEqual", a.isEqual(b))
    r.record("isEqual_reversed", b.isEqual(a))
    r.record("a_absoluteString", absText(a))
    r.record("b_absoluteString", absText(b))
}
