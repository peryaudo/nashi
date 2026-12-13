// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_nil_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X-A")
    q.allHTTPHeaderFields = nil
    r.record("is_nil", q.allHTTPHeaderFields == nil)
    r.record("value", q.value(forHTTPHeaderField: "X-A"))
}
