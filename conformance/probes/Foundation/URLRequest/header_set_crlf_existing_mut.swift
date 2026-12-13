// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_crlf_existing_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("old", forHTTPHeaderField: "X-S")
    q.setValue("new\r\nline", forHTTPHeaderField: "X-S")
    r.record("value", q.value(forHTTPHeaderField: "X-S"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
