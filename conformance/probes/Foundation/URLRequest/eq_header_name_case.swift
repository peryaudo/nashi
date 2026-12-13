// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_header_name_case(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.setValue("1", forHTTPHeaderField: "X-Case")
    b.setValue("1", forHTTPHeaderField: "x-case")
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
}
