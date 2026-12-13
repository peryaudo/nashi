// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_crlf_existing_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("old", forHTTPHeaderField: "X-A")
    q.allHTTPHeaderFields = ["X-A": "a\r\nb", "X-B": "ok"]
    r.record("a", q.value(forHTTPHeaderField: "X-A"))
    r.record("b", q.value(forHTTPHeaderField: "X-B"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
