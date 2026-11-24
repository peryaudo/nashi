// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_url_parent_segments_resolved(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b/c") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../z", relativeTo: base) else {
        r.record("url", false)
        return
    }
    guard let c = URLComponents(url: u, resolvingAgainstBaseURL: true) else {
        r.record("parsed", false)
        return
    }
    r.record("path", c.path)
    r.record("string", c.string)
}
