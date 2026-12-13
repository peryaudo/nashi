// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bridge_struct_change_after_bridge_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X")
    let n = q as NSURLRequest
    q.setValue("b", forHTTPHeaderField: "X")
    r.record("bridged", n.value(forHTTPHeaderField: "X"))
    r.record("struct", q.value(forHTTPHeaderField: "X"))
}
