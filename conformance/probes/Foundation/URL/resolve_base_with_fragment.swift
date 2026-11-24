// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_base_with_fragment(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b#frag") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "x", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
