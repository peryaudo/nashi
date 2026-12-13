// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_then_read_other_case_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.setValue("text/plain", forHTTPHeaderField: "Content-Type")
    r.record("lower", q.value(forHTTPHeaderField: "content-type"))
    r.record("upper", q.value(forHTTPHeaderField: "CONTENT-TYPE"))
    r.record("exact", q.value(forHTTPHeaderField: "Content-Type"))
}
