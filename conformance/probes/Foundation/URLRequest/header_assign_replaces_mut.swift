// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_replaces_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X-A")
    q.allHTTPHeaderFields = ["Z": "z"]
    r.record("x", q.value(forHTTPHeaderField: "X-A"))
    r.record("z", q.value(forHTTPHeaderField: "Z"))
}
