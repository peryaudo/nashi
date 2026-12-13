// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_header_value_case(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.setValue("abc", forHTTPHeaderField: "X-A")
    b.setValue("ABC", forHTTPHeaderField: "X-A")
    r.record("equal", a == b)
}
