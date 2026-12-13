// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_nil_removes_other_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("1", forHTTPHeaderField: "X-1")
    q.setValue("2", forHTTPHeaderField: "X-2")
    q.setValue(nil, forHTTPHeaderField: "X-1")
    r.record("fields", q.allHTTPHeaderFields)
}
