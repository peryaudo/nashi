// SPDX-License-Identifier: Apache-2.0
// T4: description of a long URL (300 bytes).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t4_http_300(_ r: Recorder) {
    let prefix = "http://example.com/"
    let text = prefix + String(repeating: "x", count: 300 - prefix.utf8.count)
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    let a: String? = n.absoluteString
    r.record("absoluteString_count", a?.utf8.count)
    r.record("description", n.description)
    r.record("description_count", n.description.utf8.count)
}
