// SPDX-License-Identifier: Apache-2.0
// P11: absoluteURL of an absolute receiver.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p11_absoluteURL_absolute(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a/b?c#d") else {
        r.record("unwrapped_n", false)
        return
    }
    let a = n.absoluteURL
    r.record("isNil", a == nil)
    r.record("isEqual", a.map { n.isEqual($0 as NSURL) })
    r.record("absoluteString", a?.absoluteString)
}
