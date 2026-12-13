// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_nil_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X-A")
    q.allHTTPHeaderFields = nil
    r.record("is_nil", q.allHTTPHeaderFields == nil)
    r.record("value", q.value(forHTTPHeaderField: "X-A"))
}
