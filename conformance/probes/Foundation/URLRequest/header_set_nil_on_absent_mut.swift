// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_set_nil_on_absent_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue(nil, forHTTPHeaderField: "X-A")
    r.record("fields", q.allHTTPHeaderFields)
    r.record("fields_nil", q.allHTTPHeaderFields == nil)
}
