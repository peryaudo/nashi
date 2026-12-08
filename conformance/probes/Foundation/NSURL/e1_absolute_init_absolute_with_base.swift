// SPDX-License-Identifier: Apache-2.0
// E1: init(absoluteURLWithDataRepresentation:relativeTo:) of an absolute text.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e1_absolute_init_absolute_with_base(_ r: Recorder) {
    func readings(_ n: NSURL, _ p: String) {
        let absolute: String? = n.absoluteString
        r.record(p + "relativeString", n.relativeString)
        r.record(p + "absoluteString", absolute)
        r.record(p + "baseURL_isNil", n.baseURL == nil)
        r.record(p + "scheme", n.scheme)
        r.record(p + "host", n.host)
        r.record(p + "path", n.path)
        r.record(p + "query", n.query)
        r.record(p + "fragment", n.fragment)
    }
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    let n = NSURL(absoluteURLWithDataRepresentation: Data("http://other.example/x".utf8), relativeTo: base)
    readings(n, "")
}
