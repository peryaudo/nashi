// SPDX-License-Identifier: Apache-2.0
// A1: appendingPathComponent(_:isDirectory:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a1_p_slash_inner_slash_true_other(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.org/p/") else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n.appendingPathComponent("x/y", isDirectory: true)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
