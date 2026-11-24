// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_relative_to_fragment_only(_ r: Recorder) {
    var c = URLComponents()
    c.fragment = "top"
    guard let base = URL(string: "http://example.com/a/b?old=1") else {
        r.record("base", false)
        return
    }
    let u = c.url(relativeTo: base)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
