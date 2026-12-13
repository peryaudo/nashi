// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_method_default_vs_explicit_get(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let a = URLRequest(url: u)
    var b = URLRequest(url: u)
    b.httpMethod = "GET"
    r.record("equal", a == b)
}
