// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_struct_copy_independent(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = a
    b.httpMethod = "POST"
    b.setValue("1", forHTTPHeaderField: "X-A")
    r.record("a_method", a.httpMethod)
    r.record("a_header", a.value(forHTTPHeaderField: "X-A"))
    a.timeoutInterval = 3
    r.record("b_timeout", b.timeoutInterval)
}
