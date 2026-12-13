// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_add_lf_existing_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("two", forHTTPHeaderField: "X-G")
    q.addValue("u\nv", forHTTPHeaderField: "X-G")
    r.record("value", q.value(forHTTPHeaderField: "X-G"))
    r.record("count", q.allHTTPHeaderFields?.count)
}
