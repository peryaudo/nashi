// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_dictionary_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["X-A": "1", "Y-B": "2"]
    r.record("count", q.allHTTPHeaderFields?.count)
    r.record("x", q.value(forHTTPHeaderField: "x-a"))
    r.record("y", q.value(forHTTPHeaderField: "Y-B"))
}
