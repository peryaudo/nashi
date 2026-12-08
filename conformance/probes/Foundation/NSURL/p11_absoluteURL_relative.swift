// SPDX-License-Identifier: Apache-2.0
// P11: absoluteURL of a relative receiver.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p11_absoluteURL_relative(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "b?c", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    let a = n.absoluteURL
    r.record("isNil", a == nil)
    r.record("baseURL_isNil", a.map { $0.baseURL == nil })
    r.record("relativeString", a?.relativeString)
}
