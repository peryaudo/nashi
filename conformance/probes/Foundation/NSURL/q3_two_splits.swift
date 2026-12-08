// SPDX-License-Identifier: Apache-2.0
// Q3: isEqual(_:) of two NSURL objects.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q3_two_splits(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let a = NSURL(string: "b/c", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = NSURL(string: "c", relativeTo: URL(string: "http://example.com/a/b/")!) else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("isEqual", a.isEqual(b))
    r.record("isEqual_reversed", b.isEqual(a))
    r.record("a_absoluteString", absText(a))
    r.record("b_absoluteString", absText(b))
}
