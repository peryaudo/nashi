// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_ns_mut_change_struct_after_bridge(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    var q = m as URLRequest
    q.httpMethod = "POST"
    r.record("struct_method", q.httpMethod)
    r.record("mut_method", m.httpMethod)
}
