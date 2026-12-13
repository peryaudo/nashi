// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_dictionary_other_mut(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSMutableURLRequest(url: u)
    q.allHTTPHeaderFields = ["A": "1"]
    r.record("count", q.allHTTPHeaderFields?.count)
    r.record("a", q.value(forHTTPHeaderField: "a"))
}
