// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_single_then_read_case_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["X-Only": "1"]
    r.record("lower", q.value(forHTTPHeaderField: "x-only"))
    r.record("keys", (q.allHTTPHeaderFields ?? [:]).keys.sorted())
}
