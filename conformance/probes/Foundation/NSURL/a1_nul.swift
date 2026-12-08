// SPDX-License-Identifier: Apache-2.0
// A1: U+0000 in the component of appendingPathComponent(_:isDirectory:). May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a1_nul(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let x = n.appendingPathComponent("a\u{0}b", isDirectory: false)
    r.record("isNil", x == nil)
    r.record("absoluteString", x?.absoluteString)
}
