// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_header_order_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.addValue("1", forHTTPHeaderField: "X-1")
    a.addValue("2", forHTTPHeaderField: "X-2")
    a.addValue("3", forHTTPHeaderField: "X-3")
    b.addValue("3", forHTTPHeaderField: "X-3")
    b.addValue("1", forHTTPHeaderField: "X-1")
    b.addValue("2", forHTTPHeaderField: "X-2")
    r.record("equal", a == b)
}
