// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_same_steps(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.httpMethod = "POST"
    b.httpMethod = "POST"
    a.setValue("1", forHTTPHeaderField: "X-A")
    b.setValue("1", forHTTPHeaderField: "X-A")
    r.record("equal", a == b)
    r.record("ns_isEqual", (a as NSURLRequest).isEqual(b as NSURLRequest))
    r.record("hash_equal", a.hashValue == b.hashValue)
}
