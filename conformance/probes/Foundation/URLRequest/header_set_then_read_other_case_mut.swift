// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_then_read_other_case_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("text/plain", forHTTPHeaderField: "Content-Type")
    r.record("lower", q.value(forHTTPHeaderField: "content-type"))
    r.record("upper", q.value(forHTTPHeaderField: "CONTENT-TYPE"))
    r.record("exact", q.value(forHTTPHeaderField: "Content-Type"))
}
