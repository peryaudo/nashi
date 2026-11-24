// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_false_valid(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx", encodingInvalidCharacters: false) else {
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
