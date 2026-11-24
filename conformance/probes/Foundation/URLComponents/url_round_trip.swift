// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_round_trip(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    guard let u = c.url else {
        r.record("url", false)
        return
    }
    r.record("equal", URLComponents(url: u, resolvingAgainstBaseURL: false) == c)
    r.record("absoluteString", u.absoluteString)
}
