// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_crlf_existing_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("first", forHTTPHeaderField: "X-E")
    q.addValue("p\r\nq", forHTTPHeaderField: "X-E")
    r.record("value", q.value(forHTTPHeaderField: "X-E"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
