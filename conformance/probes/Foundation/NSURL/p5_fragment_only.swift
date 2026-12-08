// SPDX-License-Identifier: Apache-2.0
// P5: a fragment-only reference against a base with a query.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p5_fragment_only(_ r: Recorder) {
    guard let base = URL(string: "http://user:pw@example.com:8080/a/b?base") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "#y", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("query", n.query)
    r.record("path", n.path)
    r.record("fragment", n.fragment)
}
