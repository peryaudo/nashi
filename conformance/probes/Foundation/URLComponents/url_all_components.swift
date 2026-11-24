// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_all_components(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "https"
    c.user = "user"
    c.password = "pass"
    c.host = "example.com"
    c.port = 8443
    c.path = "/a/b c"
    c.query = "q=1&r=two words"
    c.fragment = "frag/x"
    r.record("absoluteString", c.url?.absoluteString)
}
