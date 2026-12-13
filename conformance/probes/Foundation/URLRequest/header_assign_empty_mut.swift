// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_empty_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = [:]
    r.record("is_nil", q.allHTTPHeaderFields == nil)
    r.record("count", q.allHTTPHeaderFields?.count)
}
