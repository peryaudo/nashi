// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_struct_to_ns_keeps_values(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.httpMethod = "PUT"
    q.setValue("1", forHTTPHeaderField: "X-A")
    let n = q as NSURLRequest
    r.record("method", n.httpMethod)
    r.record("header", n.value(forHTTPHeaderField: "x-a"))
}
