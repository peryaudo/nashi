// SPDX-License-Identifier: Apache-2.0
// E1: the class method absoluteURL(withDataRepresentation:relativeTo:) without a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e1_absolute_class_no_base(_ r: Recorder) {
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
    let u = NSURL.absoluteURL(withDataRepresentation: Data("http://example.com/a?b#c".utf8), relativeTo: nil)
    urlReadings(u, "")
}
