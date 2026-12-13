// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_then_set_other_case_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["X-Only": "1"]
    q.setValue("2", forHTTPHeaderField: "x-only")
    r.record("keys", (q.allHTTPHeaderFields ?? [:]).keys.sorted())
    r.record("value", q.value(forHTTPHeaderField: "X-Only"))
}
