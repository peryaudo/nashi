// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_url_relative_unresolved(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c/d?x=1", relativeTo: base) else {
        r.record("url", false)
        return
    }
    guard let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("host", c.host)
    r.record("path", c.path)
    r.record("query", c.query)
    r.record("string", c.string)
}
