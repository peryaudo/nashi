// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_empty_headers_vs_none(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let a = URLRequest(url: u)
    var b = URLRequest(url: u)
    b.allHTTPHeaderFields = [:]
    r.record("equal", a == b)
}
