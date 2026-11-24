// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_relative_to_nil(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "example.com"
    c.path = "/p"
    let u = c.url(relativeTo: nil)
    r.record("absoluteString", u?.absoluteString)
    r.record("baseIsNil", u?.baseURL == nil)
    r.record("sameAsURL", u == c.url)
}
