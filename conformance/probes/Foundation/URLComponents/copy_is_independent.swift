// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_copy_is_independent(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    var b = c
    b.host = "other.example"
    b.queryItems = nil
    r.record("host", c.host)
    r.record("query", c.query)
    r.record("copyHost", b.host)
}
