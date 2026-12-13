// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_to_absent_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.addValue("only", forHTTPHeaderField: "X-New")
    r.record("value", q.value(forHTTPHeaderField: "X-New"))
    r.record("fields", q.allHTTPHeaderFields)
}
