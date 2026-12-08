// SPDX-License-Identifier: Apache-2.0
// A4: U+0000 in the extension of appendingPathExtension(_:). May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a4_nul(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a/b") else {
        r.record("unwrapped_n", false)
        return
    }
    let x = n.appendingPathExtension("t\u{0}xt")
    r.record("isNil", x == nil)
    r.record("absoluteString", x?.absoluteString)
}
