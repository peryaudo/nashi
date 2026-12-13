// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_crlf_absent_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.addValue("p\r\nq", forHTTPHeaderField: "X-D")
    r.record("value", q.value(forHTTPHeaderField: "X-D"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
