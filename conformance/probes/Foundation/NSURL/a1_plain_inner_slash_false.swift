// SPDX-License-Identifier: Apache-2.0
// A1: appendingPathComponent(_:isDirectory:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a1_plain_inner_slash_false(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n.appendingPathComponent("b/c", isDirectory: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
