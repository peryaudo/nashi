// SPDX-License-Identifier: Apache-2.0
// B10: baseURL bridged to NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b10_baseURL_bridged(_ r: Recorder) {
    guard let base = NSURL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "c", relativeTo: base as URL) else {
        r.record("unwrapped_n", false)
        return
    }
    let b = n.baseURL as NSURL?
    r.record("isNil", b == nil)
    r.record("isEqual", b.map { $0.isEqual(base) })
    r.record("same", b.map { $0 === base })
}
