// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_relative_to_base(_ r: Recorder) {
    var c = URLComponents()
    c.path = "c/d"
    c.query = "x=1"
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    let u = c.url(relativeTo: base)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
