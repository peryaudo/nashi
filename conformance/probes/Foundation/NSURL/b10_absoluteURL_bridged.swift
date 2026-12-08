// SPDX-License-Identifier: Apache-2.0
// B10: absoluteURL bridged to NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b10_absoluteURL_bridged(_ r: Recorder) {
    guard let n = NSURL(string: "c", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    let a = n.absoluteURL as NSURL?
    guard let expected = NSURL(string: "http://example.com/a/c") else {
        r.record("unwrapped_expected", false)
        return
    }
    r.record("isNil", a == nil)
    r.record("isEqual", a.map { $0.isEqual(expected) })
}
