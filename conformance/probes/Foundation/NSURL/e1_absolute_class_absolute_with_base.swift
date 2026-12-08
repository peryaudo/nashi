// SPDX-License-Identifier: Apache-2.0
// E1: the class method absoluteURL(withDataRepresentation:relativeTo:) of an absolute text.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e1_absolute_class_absolute_with_base(_ r: Recorder) {
    func urlReadings(_ u: URL, _ p: String) {
        r.record(p + "relativeString", u.relativeString)
        r.record(p + "absoluteString", u.absoluteString)
        r.record(p + "baseURL_isNil", u.baseURL == nil)
        r.record(p + "scheme", u.scheme)
        r.record(p + "host", u.host)
        r.record(p + "path", u.path)
        r.record(p + "query", u.query)
        r.record(p + "fragment", u.fragment)
    }
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    let u = NSURL.absoluteURL(withDataRepresentation: Data("http://other.example/x".utf8), relativeTo: base)
    urlReadings(u, "")
}
