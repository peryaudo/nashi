// SPDX-License-Identifier: Apache-2.0
// X4: a deriving member leaves the receiver unchanged.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x4_unchanged_append(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let n = NSURL(string: "http://example.com/a/./b.c?d#e") else {
        r.record("unwrapped_n", false)
        return
    }
    let before = absText(n)
    let result = n.appendingPathComponent("x", isDirectory: false)
    r.record("result_absoluteString", result?.absoluteString)
    r.record("before", before)
    r.record("after", absText(n))
}
