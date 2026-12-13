// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_replaces_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X-A")
    q.setValue("b", forHTTPHeaderField: "X-A")
    r.record("value", q.value(forHTTPHeaderField: "X-A"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
