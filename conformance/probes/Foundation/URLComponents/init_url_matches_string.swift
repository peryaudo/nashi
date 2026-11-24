// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_url_matches_string(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%20b?q=%26#f") else {
        r.record("url", false)
        return
    }
    guard let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else {
        r.record("parsed", false)
        return
    }
    r.record("equal", c == URLComponents(string: "http://example.com/a%20b?q=%26#f"))
}
