// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_crlf_absent_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["X-N": "a\r\nb"]
    r.record("value", q.value(forHTTPHeaderField: "X-N"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
