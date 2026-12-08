// SPDX-License-Identifier: Apache-2.0
// A1: appendingPathComponent(_:isDirectory:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a1_p_dotdot_false_other(_ r: Recorder) {
    guard let n = NSURL(string: "https://example.org/p/q") else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n.appendingPathComponent("..", isDirectory: false)
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
