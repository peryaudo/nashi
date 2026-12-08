// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(_:) of two NSURL objects.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q1_different_initializers(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let a = NSURL(string: "file:///nashi/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let b = NSURL(fileURLWithPath: "/nashi/a", isDirectory: false)
    r.record("isEqual", a.isEqual(b))
    r.record("isEqual_reversed", b.isEqual(a))
    r.record("a_absoluteString", absText(a))
    r.record("b_absoluteString", absText(b))
}
