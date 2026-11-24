// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_url_absolute(_ r: Recorder) {
    guard let u = URL(string: "https://u:p@example.com:444/p/q?x=1#f") else {
        r.record("url", false)
        return
    }
    guard let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("user", c.user)
    r.record("password", c.password)
    r.record("host", c.host)
    r.record("port", c.port)
    r.record("path", c.path)
    r.record("query", c.query)
    r.record("fragment", c.fragment)
}
