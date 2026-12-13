// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_then_add_key_spelling_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X-Key")
    q.addValue("b", forHTTPHeaderField: "x-key")
    r.record("keys", (q.allHTTPHeaderFields ?? [:]).keys.sorted())
    r.record("value", q.value(forHTTPHeaderField: "X-KEY"))
}
