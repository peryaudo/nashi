// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_empty_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.setValue("a", forHTTPHeaderField: "X")
    q.allHTTPHeaderFields = [:]
    r.record("is_nil", q.allHTTPHeaderFields == nil)
    r.record("count", q.allHTTPHeaderFields?.count)
}
