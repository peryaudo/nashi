// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_ns_to_struct_keeps_values(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    m.httpMethod = "PUT"
    m.timeoutInterval = 4
    let q = m as URLRequest
    r.record("method", q.httpMethod)
    r.record("timeout", q.timeoutInterval)
    r.record("url", q.url?.absoluteString)
}
