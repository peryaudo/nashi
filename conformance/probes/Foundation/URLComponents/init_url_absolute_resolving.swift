// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_url_absolute_resolving(_ r: Recorder) {
    guard let u = URL(string: "https://u:p@example.com:444/p/q?x=1#f") else {
        r.record("url", false)
        return
    }
    guard let c = URLComponents(url: u, resolvingAgainstBaseURL: true) else {
        r.record("parsed", false)
        return
    }
    r.record("string", c.string)
}
