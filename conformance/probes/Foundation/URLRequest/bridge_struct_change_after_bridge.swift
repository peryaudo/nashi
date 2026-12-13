// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_struct_change_after_bridge(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    let n = q as NSURLRequest
    q.httpMethod = "POST"
    r.record("bridged_method", n.httpMethod)
    r.record("struct_method", q.httpMethod)
}
