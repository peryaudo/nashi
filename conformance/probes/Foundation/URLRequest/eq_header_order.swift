// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_header_order(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.setValue("1", forHTTPHeaderField: "X-A")
    a.setValue("2", forHTTPHeaderField: "X-B")
    b.setValue("2", forHTTPHeaderField: "X-B")
    b.setValue("1", forHTTPHeaderField: "X-A")
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
}
